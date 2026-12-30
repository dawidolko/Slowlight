/* The loop on macOS, Windows and X11: sleep until the next frame, draw it, sleep again. */

use crate::{
    Options,
    config::Config,
    control::Running,
    gpu::{self, Gpu},
    policy::Mode,
    report,
    screen::Screen,
    system,
    watch::Watch,
};
use std::{
    sync::Arc,
    time::{Duration, Instant},
};
use winit::{
    application::ApplicationHandler,
    dpi::LogicalSize,
    event::WindowEvent,
    event_loop::{ActiveEventLoop, ControlFlow, EventLoop, OwnedDisplayHandle},
    monitor::MonitorHandle,
    window::{Window, WindowId},
};

const LOOK_AROUND: Duration = Duration::from_secs(1);

struct Place {
    window: Arc<Window>,
    monitor: Option<MonitorHandle>,
    hidden: bool,
    screen: Screen,
}

struct App {
    options: Options,
    config: Config,
    watch: Watch,
    display: OwnedDisplayHandle,
    gpu: Option<Gpu>,
    places: Vec<Place>,
    eyes: system::Eyes,
    look_at: Instant,
    end_at: Option<Instant>,
    rebuild: bool,
    problem: Option<String>,
}

pub fn run(options: Options, config: Config) -> Result<(), String> {
    let mut builder = EventLoop::builder();
    system::build(&mut builder, !options.window);
    let events = builder.build().map_err(|e| e.to_string())?;
    let mut app = App {
        display: events.owned_display_handle(),
        watch: Watch::new(&config),
        end_at: options.seconds.map(|seconds| Instant::now() + Duration::from_secs_f64(seconds)),
        options,
        config,
        gpu: None,
        places: Vec::new(),
        eyes: system::Eyes::default(),
        look_at: Instant::now(),
        rebuild: true,
        problem: None,
    };
    events.run_app(&mut app).map_err(|e| e.to_string())?;
    if let Some(gpu) = &app.gpu {
        report::write(&app.options, gpu, app.places.iter().map(|place| &place.screen))?;
    }
    app.places.clear();
    system::leave();
    app.problem.map_or(Ok(()), Err)
}

pub fn monitor_name(index: usize, monitor: &MonitorHandle) -> String {
    monitor.name().unwrap_or_else(|| format!("screen-{}", index + 1))
}

impl App {
    fn open(&mut self, events: &ActiveEventLoop) -> Result<(), String> {
        self.places.clear();
        let wanted: Vec<(String, Option<MonitorHandle>)> = if self.options.window {
            vec![("window".into(), None)]
        } else {
            events
                .available_monitors()
                .filter(|monitor| monitor.size().width > 0)
                .enumerate()
                .map(|(i, monitor)| (monitor_name(i, &monitor), Some(monitor)))
                .collect()
        };
        for (name, monitor) in wanted {
            let plain = Window::default_attributes().with_title("Slowlight").with_visible(false);
            let attributes = match &monitor {
                Some(monitor) => system::prepare(plain.with_decorations(false).with_resizable(false), monitor),
                None => plain.with_inner_size(LogicalSize::new(1280.0, 720.0)),
            };
            let window = Arc::new(events.create_window(attributes).map_err(|e| e.to_string())?);
            match &monitor {
                Some(monitor) => {
                    let _ = window.set_cursor_hittest(false);
                    system::attach(&window, monitor)?;
                }
                None => window.set_visible(true),
            }
            if self.gpu.is_none() {
                let instance = gpu::instance(Some(Box::new(self.display.clone())));
                let surface = instance.create_surface(window.clone()).map_err(|e| e.to_string())?;
                self.gpu = Some(Gpu::new(instance, Some(&surface))?);
            }
            let gpu = self.gpu.as_ref().expect("the device was just opened");
            let surface = gpu.instance.create_surface(window.clone()).map_err(|e| e.to_string())?;
            let size = window.inner_size();
            let screen =
                Screen::new(gpu, surface, (size.width, size.height), window.scale_factor(), name, &self.config)?;
            self.places.push(Place { window, monitor, hidden: false, screen });
        }
        if self.places.is_empty() {
            return Err("No screen was found.".into());
        }
        Ok(())
    }

    fn monitors_changed(&self, events: &ActiveEventLoop) -> bool {
        if self.options.window {
            return false;
        }
        let shape = |monitor: &MonitorHandle| (monitor.position(), monitor.size());
        let now: Vec<_> = events.available_monitors().map(|m| shape(&m)).filter(|(_, size)| size.width > 0).collect();
        let before: Vec<_> = self.places.iter().filter_map(|place| place.monitor.as_ref().map(shape)).collect();
        !now.is_empty() && now != before
    }

    /* Once a second: settings, battery, lock, windows over the desktop, plugged screens. */
    fn look_around(&mut self, events: &ActiveEventLoop) {
        if !self.options.window && Running::asked_to_stop() {
            events.exit();
            return;
        }
        if self.monitors_changed(events) {
            self.rebuild = true;
        }
        let Some(gpu) = &self.gpu else { return };
        let screens = self.places.iter_mut().map(|place| &mut place.screen);
        self.watch.refresh(gpu, &self.options, &mut self.config, screens);
        let (battery, locked) = (system::on_battery(), system::locked());
        for place in &mut self.places {
            let covered = !locked
                && self.config.pause_when_covered
                && place.monitor.as_ref().is_some_and(|monitor| self.eyes.covered(&place.window, monitor));
            place.screen.situation.battery = battery;
            place.screen.situation.locked = locked;
            place.screen.situation.covered = covered || place.hidden;
            place.screen.follow(&self.config, self.options.verbose);
        }
    }
}

impl ApplicationHandler for App {
    fn resumed(&mut self, _events: &ActiveEventLoop) {}

    fn window_event(&mut self, events: &ActiveEventLoop, id: WindowId, event: WindowEvent) {
        let Some(place) = self.places.iter_mut().find(|place| place.window.id() == id) else { return };
        let Some(gpu) = &self.gpu else { return };
        match event {
            WindowEvent::CloseRequested if self.options.window => events.exit(),
            WindowEvent::Destroyed => self.rebuild = true,
            WindowEvent::Resized(size) => {
                let ratio = place.window.scale_factor();
                place.screen.resize(gpu, (size.width, size.height), ratio);
            }
            WindowEvent::Occluded(hidden) => {
                place.hidden = hidden;
                place.screen.situation.covered = hidden;
                place.screen.follow(&self.config, self.options.verbose);
            }
            WindowEvent::RedrawRequested => place.screen.expose(),
            _ => {}
        }
    }

    fn about_to_wait(&mut self, events: &ActiveEventLoop) {
        let now = Instant::now();
        if self.end_at.is_some_and(|end| now >= end) {
            events.exit();
            return;
        }
        if self.rebuild {
            self.rebuild = false;
            if let Err(problem) = self.open(events) {
                self.problem = Some(problem);
                events.exit();
                return;
            }
            if self.options.verbose
                && let Some(gpu) = &self.gpu
            {
                eprintln!("{} screen(s) on {}", self.places.len(), gpu.describe());
            }
        }
        if now >= self.look_at {
            self.look_at = now + LOOK_AROUND;
            self.look_around(events);
        }
        let Some(gpu) = &self.gpu else { return };
        let mut wake = self.end_at.map_or(self.look_at, |end| end.min(self.look_at));
        for place in &mut self.places {
            if place.screen.due().is_some_and(|due| due <= Instant::now()) {
                place.screen.paint(gpu, &self.config);
            }
            if place.screen.mode() != Mode::Stop
                && let Some(due) = place.screen.due()
            {
                wake = wake.min(due);
            }
        }
        events.set_control_flow(ControlFlow::WaitUntil(wake));
    }
}

pub fn screens() -> Result<Vec<String>, String> {
    struct Names(Vec<String>);
    impl ApplicationHandler for Names {
        fn resumed(&mut self, events: &ActiveEventLoop) {
            for (i, monitor) in events.available_monitors().enumerate() {
                let size = monitor.size();
                self.0.push(format!("{}  {}x{}", monitor_name(i, &monitor), size.width, size.height));
            }
            events.exit();
        }
        fn window_event(&mut self, _: &ActiveEventLoop, _: WindowId, _: WindowEvent) {}
    }
    let mut builder = EventLoop::builder();
    system::build(&mut builder, true);
    let events = builder.build().map_err(|e| e.to_string())?;
    let mut names = Names(Vec::new());
    events.run_app(&mut names).map_err(|e| e.to_string())?;
    Ok(names.0)
}
