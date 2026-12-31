/*
 * What the window asks the computer to do. Everything about the wallpaper goes
 * through the program `slowlight` beside this one, so the window draws no
 * wallpaper itself. Tests put another desk in its place.
 */

use crate::words::words;
use eframe::egui::ColorImage;
use slowlight_settings::{autostart, config, control};
use std::{
    env::consts::EXE_SUFFIX,
    fs,
    path::PathBuf,
    process::{Command, Stdio},
};

pub trait Desk: Send + Sync {
    fn running(&self) -> bool;
    fn start(&self) -> Result<(), String>;
    fn stop(&self) -> Result<(), String>;
    fn autostart(&self) -> bool;
    fn set_autostart(&self, on: bool) -> Result<(), String>;
    fn screens(&self) -> Result<Vec<String>, String>;
    fn picture(&self, wallpaper: &str, palette: &str, hour: f64) -> Result<ColorImage, String>;
}

pub struct Computer {
    here: PathBuf,
}

impl Computer {
    pub fn new() -> Result<Self, String> {
        std::env::current_exe().map(|here| Self { here }).map_err(|e| e.to_string())
    }

    pub fn renderer(&self) -> PathBuf {
        self.here.with_file_name(format!("slowlight{EXE_SUFFIX}"))
    }

    pub fn window(&self) -> &PathBuf {
        &self.here
    }

    /* Said in words, because "No such file" would not tell anyone which file. */
    fn ready(&self) -> Result<PathBuf, String> {
        let renderer = self.renderer();
        if renderer.is_file() {
            return Ok(renderer);
        }
        Err(words(config::Config::load(&config::file()).unwrap_or_default().language).missing.clone())
    }

    fn answer(&self, words: &[&str]) -> Result<String, String> {
        let mut command = Command::new(self.ready()?);
        command.args(words).stdin(Stdio::null());
        control::detach(&mut command);
        let output = command.output().map_err(|e| e.to_string())?;
        if output.status.success() {
            Ok(String::from_utf8_lossy(&output.stdout).into_owned())
        } else {
            Err(String::from_utf8_lossy(&output.stderr).trim().to_string())
        }
    }
}

pub fn decode(bytes: &[u8]) -> Result<ColorImage, String> {
    let picture = image::load_from_memory(bytes).map_err(|e| e.to_string())?.into_rgba8();
    let size = [picture.width() as usize, picture.height() as usize];
    Ok(ColorImage::from_rgba_unmultiplied(size, &picture))
}

impl Desk for Computer {
    fn running(&self) -> bool {
        control::is_running()
    }

    fn start(&self) -> Result<(), String> {
        control::start(&self.ready()?)
    }

    fn stop(&self) -> Result<(), String> {
        control::stop()
    }

    fn autostart(&self) -> bool {
        autostart::is_on()
    }

    fn set_autostart(&self, on: bool) -> Result<(), String> {
        if on { autostart::on(&self.here, "session").map(|_| ()) } else { autostart::off() }
    }

    /* `slowlight screens` prints a name, two spaces and the size on each line. */
    fn screens(&self) -> Result<Vec<String>, String> {
        let lines = self.answer(&["screens"])?;
        Ok(lines.lines().filter_map(|line| Some(line.rsplit_once("  ")?.0.to_string())).collect())
    }

    fn picture(&self, wallpaper: &str, palette: &str, hour: f64) -> Result<ColorImage, String> {
        let path = config::folder().join(format!("preview-{}.png", std::process::id()));
        let (hour, out) = (format!("{hour:.2}"), path.to_string_lossy());
        let words = ["still", wallpaper, "--palette", palette, "--hour", &hour, "--size", "800x450", "--out", &out];
        fs::create_dir_all(config::folder()).map_err(|e| e.to_string())?;
        let picture =
            self.answer(&words).and_then(|_| fs::read(&path).map_err(|e| e.to_string())).and_then(|file| decode(&file));
        let _ = fs::remove_file(&path);
        picture
    }
}
