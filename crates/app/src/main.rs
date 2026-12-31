/* The command line of Slowlight. */

mod cover;
mod export;
mod gpu;
mod measure;
mod moment;
mod painter;
mod policy;
mod quality;
mod report;
mod run;
mod screen;
mod system;
mod watch;
#[cfg(target_os = "linux")]
mod wayland;

use config::Config;
use lexopt::prelude::*;
use slowlight_scenes::built_in;
use slowlight_settings::{autostart, config, control};
use std::{path::PathBuf, process::ExitCode};

/* A screen counts as covered from this share on, so a thin gap between windows does not keep it running. */
pub const COVERED: f64 = 0.97;

const HELP: &str = "\
Slowlight, light animated wallpapers

  slowlight list                     every wallpaper and its palettes
  slowlight set <name> [--palette p] choose one; a running wallpaper changes at once
  slowlight start                    run in the background
  slowlight stop                     end the background copy
  slowlight pause | resume           hold the motion, or go on
  slowlight run                      run in this terminal
      --still                        one frame a minute, only the light changes
      --window                       in a window instead of the desktop
      --wallpaper <name> --palette <p> --fps <n> --scale <0.2-1>   for this run only
      --for <seconds> --report <file.json> --verbose               for tests
  slowlight still <name>             save one picture
      --palette <p> --size 3840x2160 --hour 19.5 --seconds 600 --out file.png (or .jpg)
  slowlight export gnome <name>      24 pictures and the timed XML for GNOME [--palette] [--size] [--out]
  slowlight export web <name>        a folder that Lively, Plash or a browser opens [--palette] [--out]
  slowlight autostart on|off|status  start with your session
  slowlight screens                  names of the connected screens
  slowlight check <file.wgsl>        test your own wallpaper
  slowlight measure [name]           what a frame costs this computer [--size] [--hour] [--for <seconds>]
  slowlight config                   path of the settings file
";

#[derive(Debug, Default)]
pub struct Options {
    pub words: Vec<String>,
    pub palette: Option<String>,
    pub wallpaper: Option<String>,
    pub size: Option<(u32, u32)>,
    pub hour: Option<f64>,
    pub at: Option<f64>,
    pub out: Option<PathBuf>,
    pub fps: Option<u32>,
    pub scale: Option<f64>,
    pub still: bool,
    pub window: bool,
    pub verbose: bool,
    pub seconds: Option<f64>,
    pub report: Option<PathBuf>,
}

impl Options {
    fn read(mut parser: lexopt::Parser) -> Result<Self, lexopt::Error> {
        let mut options = Self::default();
        while let Some(argument) = parser.next()? {
            match argument {
                Value(word) => options.words.push(word.string()?),
                Long("palette") | Short('p') => options.palette = Some(parser.value()?.string()?),
                Long("wallpaper") => options.wallpaper = Some(parser.value()?.string()?),
                Long("size") => options.size = Some(parser.value()?.parse_with(size)?),
                Long("hour") => options.hour = Some(parser.value()?.parse_with(hour)?),
                Long("seconds") => options.at = Some(parser.value()?.parse()?),
                Long("out") | Short('o') => options.out = Some(parser.value()?.into()),
                Long("fps") => options.fps = Some(parser.value()?.parse()?),
                Long("scale") => options.scale = Some(parser.value()?.parse()?),
                Long("still") => options.still = true,
                Long("window") => options.window = true,
                Long("verbose") | Short('v') => options.verbose = true,
                Long("for") => options.seconds = Some(parser.value()?.parse()?),
                Long("report") => options.report = Some(parser.value()?.into()),
                Long("help") | Short('h') => options.words.insert(0, "help".into()),
                Long("version") | Short('V') => options.words.insert(0, "version".into()),
                _ => return Err(argument.unexpected()),
            }
        }
        Ok(options)
    }

    /* Flags of this run win over the settings file. */
    pub fn over(&self, mut config: Config) -> Config {
        if let Some(wallpaper) = &self.wallpaper {
            config.wallpaper.clone_from(wallpaper);
            config.palette.clear();
            config.playlist.clear();
            config.screens.clear();
        }
        if let Some(palette) = &self.palette {
            config.palette.clone_from(palette);
        }
        config.fps = self.fps.unwrap_or(config.fps);
        config.scale = self.scale.unwrap_or(config.scale);
        config.still |= self.still;
        config
    }
}

fn size(text: &str) -> Result<(u32, u32), String> {
    text.split_once('x')
        .and_then(|(w, h)| Some((w.parse().ok()?, h.parse().ok()?)))
        .ok_or_else(|| format!("{text:?} is not a size like 3840x2160"))
}

fn hour(text: &str) -> Result<f64, String> {
    let value = match text.split_once(':') {
        Some((h, m)) => h.parse::<f64>().ok().zip(m.parse::<f64>().ok()).map(|(h, m)| h + m / 60.0),
        None => text.parse().ok(),
    };
    value.filter(|hour| (0.0..24.0).contains(hour)).ok_or_else(|| format!("{text:?} is not an hour of the day"))
}

fn list() {
    let mut all: Vec<_> = built_in().iter().cloned().map(Ok).collect();
    all.extend(config::own_wallpapers());
    for wallpaper in all {
        match wallpaper {
            Ok(wallpaper) => {
                println!("{:<10} {}", wallpaper.id, wallpaper.summary);
                let palettes: Vec<_> = wallpaper.palettes.iter().map(|palette| palette.id.as_str()).collect();
                println!("{:<10} palettes: {}\n", "", palettes.join(", "));
            }
            Err(e) => eprintln!("{e}\n"),
        }
    }
}

fn set(options: &Options, name: &str) -> Result<(), String> {
    let wallpaper = config::find(name)?;
    let palette = options.palette.clone().unwrap_or_default();
    config::pick(&wallpaper, &palette)?;
    let name = if name.ends_with(".wgsl") {
        std::fs::canonicalize(name).map_err(|e| e.to_string())?.to_string_lossy().into_owned()
    } else {
        name.into()
    };
    let quoted = |text: &str| toml::Value::from(text).to_string();
    config::save(&[("wallpaper", quoted(&name)), ("palette", quoted(&palette)), ("playlist", "[]".into())])?;
    println!("The wallpaper is now {}.", wallpaper.title);
    if !control::is_running() {
        println!("Nothing is running yet: `slowlight start` shows it.");
    }
    Ok(())
}

fn picture(options: &Options, name: &str) -> Result<(), String> {
    let wallpaper = config::find(name)?;
    let palette = config::pick(&wallpaper, options.palette.as_deref().unwrap_or(""))?;
    let config = Config::load(&config::file())?;
    let size = options.size.unwrap_or((3840, 2160));
    let mut moment = moment::Moment::at_hour(options.hour.unwrap_or_else(|| moment::Moment::now().hour));
    moment.seconds = options.at.unwrap_or(moment.seconds);
    let path = options.out.clone().unwrap_or_else(|| export::default_picture(&wallpaper, palette, size));
    let mut studio = export::Studio::new(&wallpaper)?;
    if options.verbose {
        eprintln!("{}", studio.describe());
    }
    studio.save(&export::Shot { palette, size, moment, daylight: config.daylight()? }, &path)?;
    println!("{}", path.display());
    Ok(())
}

fn export_set(options: &Options, kind: &str, name: &str) -> Result<(), String> {
    let wallpaper = config::find(name)?;
    let palette = config::pick(&wallpaper, options.palette.as_deref().unwrap_or(""))?;
    let daylight = Config::load(&config::file())?.daylight()?;
    match kind {
        "gnome" => {
            let out = options.out.clone().unwrap_or_else(|| export::gnome_folder(&wallpaper));
            let size = options.size.unwrap_or((3840, 2160));
            let (timed, entry) = export::gnome(&wallpaper, palette, size, daylight, &out, |done| {
                eprint!("\r{done} of 24 pictures");
            })?;
            eprintln!();
            let timed = timed.display();
            println!("To use it now:\n  gsettings set org.gnome.desktop.background picture-uri 'file://{timed}'");
            println!("  gsettings set org.gnome.desktop.background picture-uri-dark 'file://{timed}'");
            println!("To find it in GNOME Settings, copy this file to ~/.local/share/gnome-background-properties/:");
            println!("  {}", entry.display());
            Ok(())
        }
        "web" => {
            let out = options.out.clone().unwrap_or_else(|| format!("slowlight-{}-web", wallpaper.id).into());
            println!("{}", export::web(&wallpaper, palette, daylight, &out)?.display());
            Ok(())
        }
        _ => Err("Export knows \"gnome\" and \"web\".".into()),
    }
}

fn start_running(options: Options) -> Result<(), String> {
    let config = options.over(Config::load(&config::file())?);
    let _running = if options.window { None } else { Some(control::Running::begin()?) };
    #[cfg(target_os = "linux")]
    if !options.window && std::env::var_os("WAYLAND_DISPLAY").is_some() {
        return wayland::run(options, config);
    }
    run::run(options, config)
}

fn screens() -> Result<Vec<String>, String> {
    #[cfg(target_os = "linux")]
    if std::env::var_os("WAYLAND_DISPLAY").is_some() {
        return wayland::outputs();
    }
    run::screens()
}

fn costs(options: &Options, name: Option<&str>) -> Result<(), String> {
    let config = options.over(Config::load(&config::file())?);
    let size = options.size.unwrap_or((2560, 1440));
    let hour = options.hour.unwrap_or_else(|| moment::Moment::now().hour);
    let chosen = match name {
        Some(name) => vec![config::find(name)?],
        None => built_in().to_vec(),
    };
    for (i, wallpaper) in chosen.iter().enumerate() {
        let cost = measure::measure(wallpaper, &config, size, hour, options.seconds.unwrap_or(10.0))?;
        if i == 0 {
            println!("{}, screen {}x{}, {hour:.1} h", cost.graphics, size.0, size.1);
            println!("wallpaper    fps  scale  GPU ms/frame  CPU ms/frame");
        }
        let gpu = cost.gpu_ms.map_or("unknown".into(), |ms| format!("{ms:.2}"));
        println!("{:<12} {:>3}  {:>5.2}  {gpu:>12}  {:>12.2}", wallpaper.id, cost.fps, cost.scale, cost.cpu_ms);
    }
    Ok(())
}

fn here() -> Result<PathBuf, String> {
    std::env::current_exe().map_err(|e| e.to_string())
}

fn switch(word: &str) -> Result<(), String> {
    match word {
        "on" => println!("Slowlight will start with your session: {}", autostart::on(&here()?, "run")?),
        "off" => {
            autostart::off()?;
            println!("Slowlight will not start with your session.");
        }
        "status" => println!("{}", if autostart::is_on() { "on" } else { "off" }),
        _ => return Err("autostart takes on, off or status".into()),
    }
    Ok(())
}

fn command(options: Options) -> Result<(), String> {
    let words = options.words.clone();
    let words: Vec<&str> = words.iter().map(String::as_str).collect();
    match words[..] {
        [] | ["help", ..] => print!("{HELP}"),
        ["version", ..] => println!("slowlight {}", env!("CARGO_PKG_VERSION")),
        ["list"] => list(),
        ["set", name] => set(&options, name)?,
        ["run"] => start_running(options)?,
        ["start"] => {
            control::start(&here()?)?;
            println!("Slowlight is running. `slowlight stop` ends it.");
        }
        ["stop"] => control::stop()?,
        ["pause"] => config::save(&[("paused", "true".into())])?,
        ["resume"] => config::save(&[("paused", "false".into())])?,
        ["still", name] => picture(&options, name)?,
        ["export", kind, name] => export_set(&options, kind, name)?,
        ["autostart", word] => switch(word)?,
        ["screens"] => screens()?.iter().for_each(|name| println!("{name}")),
        ["check", name] => {
            let wallpaper = config::find(name)?;
            println!("{}: header and shader are fine, palettes: {}", wallpaper.title, wallpaper.palettes.len());
        }
        ["measure"] => costs(&options, None)?,
        ["measure", name] => costs(&options, Some(name))?,
        ["config"] => println!("{}", config::write_first()?.display()),
        _ => return Err(format!("I do not know this command.\n\n{HELP}")),
    }
    Ok(())
}

fn main() -> ExitCode {
    let result = Options::read(lexopt::Parser::from_env()).map_err(|e| e.to_string()).and_then(command);
    match result {
        Ok(()) => ExitCode::SUCCESS,
        Err(problem) => {
            eprintln!("{problem}");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sizes_and_hours_are_read_or_refused() {
        assert_eq!(size("3840x2160"), Ok((3840, 2160)));
        assert!(size("4k").is_err());
        assert_eq!(hour("19:30"), Ok(19.5));
        assert_eq!(hour("7.25"), Ok(7.25));
        assert!(hour("24").is_err());
    }

    #[test]
    fn flags_win_over_the_file() {
        let read = |line: &[&str]| Options::read(lexopt::Parser::from_args(line)).unwrap();
        let config = Config { palette: "namib".into(), ..Config::default() };
        let options = read(&["run", "--wallpaper", "ink", "--fps", "12", "--still"]);
        let now = options.over(config);
        assert_eq!((now.wallpaper.as_str(), now.palette.as_str(), now.fps, now.still), ("ink", "", 12, true));
    }
}
