/*
 * Clicks through the window without a screen, and takes its pictures. With
 * SLOWLIGHT_PICTURES set to a folder the pictures are saved there; without a
 * graphics card, real or software, set nothing and only the clicks are tested.
 */

use crate::{
    desk::{Desk, decode},
    gallery::{Gallery, Page, clock},
    look::dress,
    words::words,
};
use eframe::egui::{ColorImage, Theme, Vec2};
use egui_kittest::{Harness, kittest::Queryable};
use slowlight_settings::config::{self, Config, Language, OnBattery};
use std::{
    env, fs,
    path::PathBuf,
    sync::{
        Arc, Mutex, MutexGuard,
        atomic::{AtomicBool, Ordering::SeqCst},
    },
    thread::sleep,
    time::Duration,
};

#[derive(Default)]
struct Pretend {
    running: AtomicBool,
    autostart: AtomicBool,
    one_screen: bool,
}

impl Desk for Pretend {
    fn running(&self) -> bool {
        self.running.load(SeqCst)
    }
    fn start(&self) -> Result<(), String> {
        self.running.store(true, SeqCst);
        Ok(())
    }
    fn stop(&self) -> Result<(), String> {
        self.running.store(false, SeqCst);
        Ok(())
    }
    fn autostart(&self) -> bool {
        self.autostart.load(SeqCst)
    }
    fn set_autostart(&self, on: bool) -> Result<(), String> {
        self.autostart.store(on, SeqCst);
        Ok(())
    }
    fn screens(&self) -> Result<Vec<String>, String> {
        Ok(["Built-in display", "DELL U2723QE"]
            .into_iter()
            .take(2 - usize::from(self.one_screen))
            .map(Into::into)
            .collect())
    }
    fn picture(&self, wallpaper: &str, _palette: &str, _hour: f64) -> Result<ColorImage, String> {
        let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join(format!("../../docs/readme/{wallpaper}.webp"));
        decode(&fs::read(path).map_err(|e| e.to_string())?)
    }
}

/* The test tool leaves an empty edge of eight points around the window. */
const EDGE: u32 = 12;

type Window = Harness<'static, Gallery>;

/* The settings folder is one for the whole process, so the tests that write to it take turns. */
fn empty_folder(name: &str) -> MutexGuard<'static, ()> {
    static TURN: Mutex<()> = Mutex::new(());
    let turn = TURN.lock().unwrap_or_else(|broken| broken.into_inner());
    let folder = env::temp_dir().join(format!("slowlight-{}-{name}", std::process::id()));
    let _ = fs::remove_dir_all(&folder);
    unsafe { env::set_var("SLOWLIGHT_HOME", &folder) };
    turn
}

fn open(desk: &Arc<Pretend>, size: Vec2, theme: Theme, draws: bool) -> Window {
    let mut builder = Harness::builder().with_size(size).with_theme(theme).with_pixels_per_point(1.5);
    builder = builder.with_context_setup(dress);
    if draws {
        builder = builder.wgpu();
    }
    let context = eframe::egui::Context::default();
    let mut window =
        builder.build_ui_state(|ui, gallery: &mut Gallery| gallery.draw(ui), Gallery::new(&context, desk.clone()));
    settle(&mut window);
    window
}

/* The answers come from threads, so they need a moment. */
fn settle(window: &mut Window) {
    for _ in 0..6 {
        sleep(Duration::from_millis(60));
        window.run_steps(2);
    }
}

fn click(window: &mut Window, name: &str) {
    window.get_by_label(name).click();
    settle(window);
}

fn now() -> Config {
    Config::load(&config::file()).unwrap()
}

#[test]
fn a_wallpaper_is_chosen_and_started() {
    let _turn = empty_folder("choose");
    let desk = Arc::new(Pretend::default());
    let mut window = open(&desk, Vec2::new(1120.0, 740.0), Theme::Light, false);
    let t = words(Language::En);
    click(&mut window, "Balloons");
    click(&mut window, "Lagoon");
    assert_eq!(now().wallpaper, "dunes", "looking must not change the desktop");
    click(&mut window, &t.use_it);
    assert_eq!((now().wallpaper.as_str(), now().palette.as_str()), ("balloons", "lagoon"));
    assert!(desk.running());
    window.get_by_label(&format!("Balloons, {}", t.in_use));
    click(&mut window, &t.pause);
    assert!(now().paused);
    click(&mut window, &t.resume);
    assert!(!now().paused);
}

#[test]
fn every_setting_reaches_the_file() {
    let _turn = empty_folder("settings");
    let desk = Arc::new(Pretend::default());
    let mut window = open(&desk, Vec2::new(1120.0, 740.0), Theme::Light, false);
    let t = words(Language::En);
    click(&mut window, &t.settings);
    click(&mut window, &t.follow);
    assert_eq!(now().fixed_hour(), Some(18.5));
    click(&mut window, &t.follow);
    assert_eq!(now().fixed_hour(), None);
    click(&mut window, &t.battery_slow);
    assert_eq!(now().on_battery, OnBattery::Slow);
    click(&mut window, &t.covered);
    assert!(!now().pause_when_covered);
    click(&mut window, &t.autostart);
    assert!(desk.autostart());
    click(&mut window, "Polski");
    assert_eq!(now().language, Language::Pl);
    window.get_by_label(&words(Language::Pl).autostart);
}

#[test]
fn a_mistake_in_the_file_is_shown_and_not_overwritten() {
    let _turn = empty_folder("mistake");
    config::write_first().unwrap();
    let text = fs::read_to_string(config::file()).unwrap() + "\n[wrong]\n";
    fs::write(config::file(), &text).unwrap();
    let desk = Arc::new(Pretend::default());
    let mut window = open(&desk, Vec2::new(1120.0, 740.0), Theme::Light, false);
    click(&mut window, &words(Language::En).use_it);
    assert_eq!(fs::read_to_string(config::file()).unwrap(), text);
    assert!(window.query_all_by_label_contains("wrong").next().is_some());
}

#[test]
fn hours_read_as_a_clock() {
    assert_eq!((clock(6.5), clock(23.999), clock(0.0)), ("06:30".into(), "00:00".into(), "00:00".into()));
}

#[test]
fn pictures_of_the_window() {
    let Some(folder) = env::var_os("SLOWLIGHT_PICTURES").map(PathBuf::from) else { return };
    fs::create_dir_all(&folder).unwrap();
    let wide = Vec2::new(1120.0, 740.0);
    let small = Vec2::new(720.0, 560.0);
    let cases = [
        ("gallery-light", wide, Theme::Light, Language::En, Page::Wallpapers, "balloons"),
        ("gallery-dark", wide, Theme::Dark, Language::En, Page::Wallpapers, "leadlight"),
        ("gallery-pl-dark", wide, Theme::Dark, Language::Pl, Page::Wallpapers, "riverside"),
        ("gallery-small", small, Theme::Light, Language::Pl, Page::Wallpapers, "dunes"),
        ("settings-light", wide, Theme::Light, Language::En, Page::Settings, "dunes"),
        ("settings-dark", wide, Theme::Dark, Language::Pl, Page::Settings, "dunes"),
        ("settings-small", small, Theme::Light, Language::Pl, Page::Settings, "dunes"),
    ];
    for (name, size, theme, language, page, wallpaper) in cases {
        let _turn = empty_folder(name);
        let word = if language == Language::Pl { "\"pl\"" } else { "\"en\"" };
        config::save(&[("wallpaper", format!("\"{wallpaper}\"")), ("language", word.into())]).unwrap();
        let desk = Arc::new(Pretend {
            running: AtomicBool::new(true),
            one_screen: name == "gallery-dark",
            ..Default::default()
        });
        let mut window = open(&desk, size, theme, true);
        window.state_mut().page = page;
        settle(&mut window);
        let picture = window.render().unwrap();
        let (width, height) = (picture.width() - 2 * EDGE, picture.height() - 2 * EDGE);
        let picture = image::imageops::crop_imm(&picture, EDGE, EDGE, width, height).to_image();
        picture.save(folder.join(format!("{name}.png"))).unwrap();
    }
}
