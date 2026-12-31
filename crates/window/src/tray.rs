/*
 * The icon beside the clock and its menu. It is a small process of its own and
 * draws nothing. The window is a second process that it starts when asked, so
 * all the memory of the window is given back when it closes.
 */

use crate::{
    desk::{Computer, Desk},
    words::words,
};
use slowlight_settings::{
    config::{self, Config, Language},
    control,
};
use std::{
    process::{Child, Command, Stdio},
    sync::Arc,
    time::Duration,
};
use tray_icon::{
    Icon, TrayIcon, TrayIconBuilder,
    menu::{CheckMenuItem, Menu, MenuEvent, MenuItem, PredefinedMenuItem},
};

/* How often the menu looks whether the terminal or the window has changed something. */
const LOOK_AROUND: Duration = Duration::from_secs(2);

struct Items {
    open: MenuItem,
    next: MenuItem,
    pause: CheckMenuItem,
    quit: MenuItem,
}

pub struct Tray {
    computer: Computer,
    items: Items,
    language: Language,
    window: Option<Child>,
    _icon: TrayIcon,
}

fn icon() -> Result<Icon, String> {
    let bytes: &[u8] = if cfg!(target_os = "macos") {
        include_bytes!("../icons/mark-template.png")
    } else {
        include_bytes!("../icons/mark.png")
    };
    let picture = image::load_from_memory(bytes).map_err(|e| e.to_string())?.into_rgba8();
    let (width, height) = picture.dimensions();
    Icon::from_rgba(picture.into_raw(), width, height).map_err(|e| e.to_string())
}

impl Tray {
    fn new(computer: Computer) -> Result<Self, String> {
        let config = Config::load(&config::file()).unwrap_or_default();
        let t = words(config.language);
        let items = Items {
            open: MenuItem::with_id("open", &t.open, true, None),
            next: MenuItem::with_id("next", &t.next, true, None),
            pause: CheckMenuItem::with_id("pause", &t.pause, true, config.paused, None),
            quit: MenuItem::with_id("quit", &t.quit, true, None),
        };
        let menu = Menu::new();
        let lines = [PredefinedMenuItem::separator(), PredefinedMenuItem::separator()];
        menu.append_items(&[&items.open, &lines[0], &items.next, &items.pause, &lines[1], &items.quit])
            .map_err(|e| e.to_string())?;
        let builder =
            TrayIconBuilder::new().with_id("slowlight").with_menu(Box::new(menu)).with_tooltip("Slowlight");
        #[cfg(target_os = "macos")]
        let builder = builder.with_icon_templated(icon()?);
        #[cfg(not(target_os = "macos"))]
        let builder = builder.with_icon(icon()?);
        let icon = builder.build().map_err(|e| e.to_string())?;
        Ok(Self { computer, items, language: config.language, window: None, _icon: icon })
    }

    fn refresh(&mut self) {
        if self.window.as_mut().is_some_and(|window| window.try_wait().is_ok_and(|status| status.is_some())) {
            self.window = None;
        }
        let Ok(config) = Config::load(&config::file()) else { return };
        if self.items.pause.is_checked() != config.paused {
            self.items.pause.set_checked(config.paused);
        }
        if self.language != config.language {
            self.language = config.language;
            let t = words(config.language);
            self.items.open.set_text(&t.open);
            self.items.next.set_text(&t.next);
            self.items.pause.set_text(&t.pause);
            self.items.quit.set_text(&t.quit);
        }
    }

    fn open(&mut self) -> Result<(), String> {
        if self.window.is_some() {
            return control::ask("show");
        }
        let mut command = Command::new(self.computer.window());
        command.arg("window").stdin(Stdio::null()).stdout(Stdio::null()).stderr(Stdio::null());
        control::detach(&mut command);
        self.window = Some(command.spawn().map_err(|e| e.to_string())?);
        Ok(())
    }

    fn act(&mut self, id: &str) -> Result<(), String> {
        let config = Config::load(&config::file())?;
        match id {
            "open" => self.open()?,
            "next" => {
                config::save(&next(&config))?;
                if !self.computer.running() {
                    self.computer.start()?;
                }
            }
            "pause" => config::save(&[("paused", (!config.paused).to_string())])?,
            "quit" => {
                if let Some(window) = &mut self.window {
                    let _ = window.kill();
                }
                if self.computer.running() {
                    self.computer.stop()?;
                }
            }
            _ => {}
        }
        self.refresh();
        Ok(())
    }
}

/* The wallpaper after the present one in the order of the window, in its first colours. */
fn next(config: &Config) -> [(&'static str, String); 3] {
    let scenes = crate::scenes::all();
    let at = scenes.iter().position(|scene| scene.wallpaper.id == config.wallpaper);
    let id = &scenes[at.map_or(0, |at| (at + 1) % scenes.len())].wallpaper.id;
    [("wallpaper", toml::Value::from(id.as_str()).to_string()), ("palette", "\"\"".into()), ("playlist", "[]".into())]
}

fn answer(tray: &mut Tray, event: &MenuEvent) -> bool {
    if let Err(problem) = tray.act(event.id().as_ref()) {
        eprintln!("{problem}");
    }
    event.id().as_ref() != "quit"
}

/* The menu lives on D-Bus in a thread of its own, so this one only waits. */
#[cfg(target_os = "linux")]
pub fn run(computer: Computer) -> Result<(), String> {
    use std::sync::mpsc::{RecvTimeoutError, channel};
    let (sender, events) = channel();
    MenuEvent::set_event_handler(Some(Arc::new(move |event| _ = sender.send(event))));
    let mut tray = Tray::new(computer)?;
    loop {
        match events.recv_timeout(LOOK_AROUND) {
            Ok(event) if !answer(&mut tray, &event) => return Ok(()),
            Err(RecvTimeoutError::Disconnected) => return Err("The menu is gone.".into()),
            Ok(_) => {}
            Err(RecvTimeoutError::Timeout) => tray.refresh(),
        }
    }
}

#[cfg(not(target_os = "linux"))]
pub fn run(computer: Computer) -> Result<(), String> {
    use std::time::Instant;
    use winit::{
        application::ApplicationHandler,
        event::{StartCause, WindowEvent},
        event_loop::{ActiveEventLoop, ControlFlow, EventLoop},
        window::WindowId,
    };

    struct Loop {
        computer: Option<Computer>,
        tray: Option<Tray>,
        problem: Option<String>,
    }

    impl ApplicationHandler<MenuEvent> for Loop {
        fn new_events(&mut self, events: &ActiveEventLoop, cause: StartCause) {
            if matches!(cause, StartCause::ResumeTimeReached { .. })
                && let Some(tray) = &mut self.tray
            {
                tray.refresh();
            }
            events.set_control_flow(ControlFlow::WaitUntil(Instant::now() + LOOK_AROUND));
        }

        /* macOS wants the icon made after its event loop has begun. */
        fn resumed(&mut self, events: &ActiveEventLoop) {
            let Some(computer) = self.computer.take() else { return };
            match Tray::new(computer) {
                Ok(tray) => self.tray = Some(tray),
                Err(problem) => {
                    self.problem = Some(problem);
                    events.exit();
                }
            }
        }

        fn user_event(&mut self, events: &ActiveEventLoop, event: MenuEvent) {
            if self.tray.as_mut().is_some_and(|tray| !answer(tray, &event)) {
                events.exit();
            }
        }

        fn window_event(&mut self, _: &ActiveEventLoop, _: WindowId, _: WindowEvent) {}
    }

    let mut builder = EventLoop::<MenuEvent>::with_user_event();
    #[cfg(target_os = "macos")]
    {
        use winit::platform::macos::{ActivationPolicy, EventLoopBuilderExtMacOS};
        builder.with_activation_policy(ActivationPolicy::Accessory);
    }
    let events = builder.build().map_err(|e| e.to_string())?;
    let proxy = events.create_proxy();
    MenuEvent::set_event_handler(Some(Arc::new(move |event| _ = proxy.send_event(event))));
    let mut state = Loop { computer: Some(computer), tray: None, problem: None };
    events.run_app(&mut state).map_err(|e| e.to_string())?;
    state.problem.map_or(Ok(()), Err)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn next_goes_round_and_clears_the_colours() {
        let scenes = crate::scenes::all();
        let last = scenes.last().unwrap().wallpaper.id.clone();
        let config = Config { wallpaper: last, palette: "namib".into(), ..Config::default() };
        let [wallpaper, palette, _] = next(&config);
        assert_eq!(wallpaper.1, format!("\"{}\"", scenes[0].wallpaper.id));
        assert_eq!(palette.1, "\"\"");
    }
}
