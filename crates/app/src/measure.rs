/* `slowlight measure`: draws frames off screen at the real pace and asks the graphics card what they cost. */

use crate::{
    config::Config,
    gpu::{self, Gpu},
    moment::Moment,
    painter::{Look, Painter},
    quality::Quality,
};
use slowlight_scenes::Wallpaper;
use std::{
    thread::sleep,
    time::{Duration, Instant},
};
use wgpu::{TextureFormat, TextureUsages};

pub struct Cost {
    pub graphics: String,
    pub fps: u32,
    pub scale: f64,
    pub cpu_ms: f64,
    pub gpu_ms: Option<f64>,
}

/* The first half lets the render scale and the clock of the card settle; only the second half counts. */
pub fn measure(
    wallpaper: &Wallpaper,
    config: &Config,
    size: (u32, u32),
    hour: f64,
    seconds: f64,
) -> Result<Cost, String> {
    let gpu = Gpu::new(gpu::instance(None), None)?;
    let format = TextureFormat::Bgra8Unorm;
    let mut painter = Painter::new(&gpu, wallpaper, format);
    let mut quality = Quality::new((config.scale > 0.0).then_some(config.scale), config.frame_budget(wallpaper.fps));
    let view = gpu.texture(size, format, TextureUsages::empty()).create_view(&Default::default());
    let (sunrise, sunset) = config.daylight()?;
    let fps = config.fps.min(wallpaper.fps).max(1);
    let frames = (seconds * f64::from(fps)).round().max(8.0) as u32;
    let begun = Instant::now();
    let (mut cpu, mut drawn, mut graphics, mut measured) = (0.0, 0, 0.0, 0);
    for frame in 0..frames {
        let due = begun + Duration::from_secs_f64(f64::from(frame) / f64::from(fps));
        sleep(due.saturating_duration_since(Instant::now()));
        let counts = frame >= frames / 2;
        let start = Instant::now();
        if let Some(spent) = painter.measured(&gpu) {
            quality.frame_took(spent);
            if counts {
                graphics += spent;
                measured += 1;
            }
        }
        let moment = Moment { hour, ..Moment::now() };
        let look = Look { palette: &wallpaper.palettes[0], sunrise, sunset, ratio: 1.0, moment };
        painter.draw(&gpu, &view, size, quality.scale(), &look, false);
        if counts {
            cpu += start.elapsed().as_secs_f64() * 1e3;
            drawn += 1;
        }
    }
    Ok(Cost {
        graphics: gpu.describe(),
        fps,
        scale: quality.scale(),
        cpu_ms: cpu / f64::from(drawn),
        gpu_ms: (measured > 0).then(|| graphics / f64::from(measured)),
    })
}
