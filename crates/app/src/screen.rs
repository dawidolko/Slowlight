/* One screen: its surface, its wallpaper, its frame clock and its own reason to rest. */

use crate::{
    config::{self, Config},
    gpu::Gpu,
    moment::Moment,
    painter::{Look, Painter},
    policy::{Mode, Situation, mode},
    quality::Quality,
};
use slowlight_scenes::{Palette, Wallpaper};
use std::time::{Duration, Instant};
use wgpu::{CurrentSurfaceTexture, PresentMode, Surface, SurfaceColorSpace, SurfaceConfiguration, TextureUsages};

const MINUTE: Duration = Duration::from_secs(60);

#[derive(Clone, Copy, Debug, Default)]
pub struct Tally {
    pub frames: u64,
    pub measured: u64,
    pub gpu_ms: f64,
    pub cpu_ms: f64,
    pub stopped: Duration,
}

pub struct Screen {
    pub name: String,
    pub situation: Situation,
    pub tally: Tally,
    surface: Surface<'static>,
    shape: SurfaceConfiguration,
    ratio: f64,
    wallpaper: Wallpaper,
    palette: Palette,
    painter: Painter,
    quality: Quality,
    mode: Mode,
    due: Instant,
    frozen: Option<f64>,
    rested: Option<Instant>,
}

fn chosen(config: &Config, name: &str) -> Result<(Wallpaper, Palette), String> {
    let hours = chrono::Local::now().timestamp().max(0) as u64 / 3600;
    let (wallpaper, palette) = config.choice(name, hours);
    let wallpaper = config::find(wallpaper)?;
    let palette = config::pick(&wallpaper, palette)?.clone();
    Ok((wallpaper, palette))
}

fn quality(config: &Config, wallpaper: &Wallpaper) -> Quality {
    Quality::new((config.scale > 0.0).then_some(config.scale), config.frame_budget(wallpaper.fps))
}

impl Screen {
    pub fn new(
        gpu: &Gpu,
        surface: Surface<'static>,
        size: (u32, u32),
        ratio: f64,
        name: String,
        config: &Config,
    ) -> Result<Self, String> {
        let able = surface.get_capabilities(&gpu.adapter);
        let plain = able.formats.iter().copied().find(|format| !format.has_srgb_suffix());
        let format = plain.or(able.formats.first().copied()).ok_or("The screen offers no pixel format.")?;
        let shape = SurfaceConfiguration {
            usage: TextureUsages::RENDER_ATTACHMENT,
            format,
            color_space: SurfaceColorSpace::Auto,
            width: size.0.max(1),
            height: size.1.max(1),
            present_mode: PresentMode::AutoVsync,
            desired_maximum_frame_latency: 2,
            alpha_mode: able.alpha_modes[0],
            view_formats: vec![],
        };
        surface.configure(&gpu.device, &shape);
        let (wallpaper, palette) = chosen(config, &name)?;
        let painter = Painter::new(gpu, &wallpaper, format);
        let mode = mode(config, wallpaper.fps, Situation::default());
        let start = quality(config, &wallpaper);
        Ok(Self {
            name,
            situation: Situation::default(),
            tally: Tally::default(),
            surface,
            shape,
            ratio,
            wallpaper,
            palette,
            painter,
            quality: start,
            mode,
            due: Instant::now(),
            frozen: None,
            rested: None,
        })
    }

    pub fn resize(&mut self, gpu: &Gpu, size: (u32, u32), ratio: f64) {
        if size.0 == 0 || size.1 == 0 || (size == (self.shape.width, self.shape.height) && ratio == self.ratio) {
            return;
        }
        (self.shape.width, self.shape.height, self.ratio) = (size.0, size.1, ratio);
        self.surface.configure(&gpu.device, &self.shape);
        self.due = Instant::now();
    }

    /* Reads the settings again. A wallpaper with a mistake leaves the present one in place. */
    pub fn apply(&mut self, gpu: &Gpu, config: &Config) -> Result<(), String> {
        let (wallpaper, palette) = chosen(config, &self.name)?;
        if wallpaper.source != self.wallpaper.source {
            self.painter = Painter::new(gpu, &wallpaper, self.shape.format);
        }
        self.wallpaper = wallpaper;
        self.palette = palette;
        self.quality = quality(config, &self.wallpaper);
        self.due = Instant::now();
        Ok(())
    }

    pub fn follow(&mut self, config: &Config, verbose: bool) {
        let next = mode(config, self.wallpaper.fps, self.situation);
        if next == self.mode {
            return;
        }
        if verbose {
            eprintln!("{}: {:?} -> {next:?}", self.name, self.mode);
        }
        let now = Instant::now();
        match next {
            Mode::Stop => self.rested = Some(now),
            _ => {
                if let Some(since) = self.rested.take() {
                    self.tally.stopped += since.elapsed();
                }
                self.due = now;
            }
        }
        if matches!(next, Mode::Run(_)) {
            self.frozen = None;
        }
        self.mode = next;
    }

    pub fn mode(&self) -> Mode {
        self.mode
    }

    pub fn scale(&self) -> f64 {
        self.quality.scale()
    }

    pub fn stopped(&self) -> Duration {
        self.tally.stopped + self.rested.map_or(Duration::ZERO, |since| since.elapsed())
    }

    /* When the next frame is wanted, or None while the screen rests. */
    pub fn due(&self) -> Option<Instant> {
        (self.mode != Mode::Stop).then_some(self.due)
    }

    pub fn expose(&mut self) {
        self.due = Instant::now();
    }

    pub fn paint(&mut self, gpu: &Gpu, config: &Config) {
        let begun = Instant::now();
        let step = match self.mode {
            Mode::Run(fps) => Duration::from_secs_f64(1.0 / f64::from(fps)),
            _ => MINUTE,
        };
        self.due += step;
        if self.due < begun {
            self.due = begun + step;
        }
        if let Some(spent) = self.painter.measured(gpu) {
            self.quality.frame_took(spent);
            self.tally.measured += 1;
            self.tally.gpu_ms += spent;
        }
        let picture = match self.surface.get_current_texture() {
            CurrentSurfaceTexture::Success(picture) | CurrentSurfaceTexture::Suboptimal(picture) => picture,
            CurrentSurfaceTexture::Outdated | CurrentSurfaceTexture::Lost => {
                self.surface.configure(&gpu.device, &self.shape);
                self.due = begun + Duration::from_millis(50);
                return;
            }
            _ => return,
        };
        let mut moment = Moment::now();
        moment.hour = config.fixed_hour().unwrap_or(moment.hour);
        if self.mode == Mode::Still {
            moment.seconds = *self.frozen.get_or_insert(moment.seconds);
        }
        let (sunrise, sunset) = config.daylight().unwrap_or((6.5, 20.0));
        let look = Look { palette: &self.palette, sunrise, sunset, ratio: self.ratio, moment };
        let output = (self.shape.width, self.shape.height);
        let scale = if self.mode == Mode::Still { 1.0 } else { self.quality.scale() };
        let view = picture.texture.create_view(&Default::default());
        let whole = self.mode == Mode::Still;
        self.painter.draw(gpu, &view, output, scale, &look, whole);
        gpu.queue.present(picture);
        self.tally.frames += 1;
        self.tally.cpu_ms += begun.elapsed().as_secs_f64() * 1e3;
    }
}
