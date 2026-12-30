/* Notices a changed config.toml, or a changed .wgsl file while its author works on it. */

use crate::{
    Options,
    config::{self, Config},
    gpu::Gpu,
    screen::Screen,
};
use std::{
    fs,
    path::{Path, PathBuf},
    time::SystemTime,
};

pub struct Watch {
    files: Vec<(PathBuf, Option<SystemTime>)>,
    hour: u64,
}

fn written(path: &Path) -> Option<SystemTime> {
    fs::metadata(path).and_then(|about| about.modified()).ok()
}

fn hour() -> u64 {
    chrono::Local::now().timestamp().max(0) as u64 / 3600
}

impl Watch {
    pub fn new(config: &Config) -> Self {
        let mut files = vec![config::file()];
        let screens = config.screens.iter().map(|choice| &choice.wallpaper);
        for name in screens.chain(&config.playlist).chain([&config.wallpaper]) {
            if name.ends_with(".wgsl") {
                files.push(name.into());
            } else {
                files.push(config::folder().join("wallpapers").join(format!("{name}.wgsl")));
            }
        }
        Self { files: files.into_iter().map(|path| (path.clone(), written(&path))).collect(), hour: hour() }
    }

    /* Gives new settings to every screen. A mistake in them is printed and the old ones stay. */
    pub fn refresh<'a>(
        &mut self,
        gpu: &Gpu,
        options: &Options,
        config: &mut Config,
        screens: impl Iterator<Item = &'a mut Screen>,
    ) {
        match self.changed() {
            Some(Ok(next)) => *config = options.over(next),
            Some(Err(e)) => return eprintln!("{e}"),
            None => return,
        }
        for screen in screens {
            if let Err(e) = screen.apply(gpu, config) {
                eprintln!("{e}");
            }
        }
    }

    fn changed(&mut self) -> Option<Result<Config, String>> {
        let touched = self.files.iter().any(|(path, before)| written(path) != *before);
        if !touched && hour() == self.hour {
            return None;
        }
        self.hour = hour();
        self.files.iter_mut().for_each(|(path, before)| *before = written(path));
        Some(Config::load(&config::file()))
    }
}
