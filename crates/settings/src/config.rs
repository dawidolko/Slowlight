/* config.toml: reading it, changing one setting without losing comments, and finding its folder. */

use serde::Deserialize;
use slowlight_scenes::{Palette, Wallpaper, built_in};
use std::{
    env, fs,
    path::{Path, PathBuf},
};
use toml_edit::{ArrayOfTables, DocumentMut, Item, Table, value};

const FIRST: &str = include_str!("../../../docs/config.example.toml");

#[derive(Clone, Copy, Debug, Default, Deserialize, PartialEq)]
#[serde(rename_all = "lowercase")]
pub enum OnBattery {
    #[default]
    Still,
    Slow,
    Run,
}

/* The language of the window and its menu. The command line speaks English. */
#[derive(Clone, Copy, Debug, Default, Deserialize, PartialEq)]
#[serde(rename_all = "lowercase")]
pub enum Language {
    #[default]
    En,
    Pl,
}

#[derive(Clone, Debug, Deserialize)]
#[serde(default, deny_unknown_fields)]
pub struct Config {
    pub wallpaper: String,
    pub palette: String,
    pub fps: u32,
    pub scale: f64,
    pub gpu_share: f64,
    pub pause_when_covered: bool,
    pub on_battery: OnBattery,
    pub still: bool,
    pub paused: bool,
    pub sunrise: String,
    pub sunset: String,
    pub hour: String,
    pub playlist: Vec<String>,
    pub change_hours: u32,
    pub language: Language,
    #[serde(rename = "screen")]
    pub screens: Vec<ScreenChoice>,
}

#[derive(Clone, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ScreenChoice {
    pub name: String,
    pub wallpaper: String,
    #[serde(default)]
    pub palette: String,
}

impl Default for Config {
    fn default() -> Self {
        Self {
            wallpaper: "dunes".into(),
            palette: String::new(),
            fps: 24,
            scale: 0.0,
            gpu_share: 0.2,
            pause_when_covered: true,
            on_battery: OnBattery::Still,
            still: false,
            paused: false,
            sunrise: "06:30".into(),
            sunset: "20:00".into(),
            hour: String::new(),
            playlist: Vec::new(),
            change_hours: 24,
            language: Language::En,
            screens: Vec::new(),
        }
    }
}

fn clock_time(text: &str) -> Result<f64, String> {
    let wrong = || format!("{text:?} is not a time like \"06:30\"");
    let (hours, minutes) = text.split_once(':').ok_or_else(wrong)?;
    let (hours, minutes): (u32, u32) = (hours.parse().map_err(|_| wrong())?, minutes.parse().map_err(|_| wrong())?);
    if hours > 23 || minutes > 59 {
        return Err(wrong());
    }
    Ok(f64::from(hours) + f64::from(minutes) / 60.0)
}

impl Config {
    pub fn parse(text: &str) -> Result<Self, String> {
        let config: Self = toml::from_str(text).map_err(|e| e.to_string())?;
        config.daylight()?;
        if !config.hour.is_empty() {
            clock_time(&config.hour)?;
        }
        Ok(config)
    }

    pub fn load(path: &Path) -> Result<Self, String> {
        match fs::read_to_string(path) {
            Ok(text) => Self::parse(&text).map_err(|e| format!("{}: {e}", path.display())),
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => Ok(Self::default()),
            Err(e) => Err(format!("{}: {e}", path.display())),
        }
    }

    pub fn daylight(&self) -> Result<(f64, f64), String> {
        let (sunrise, sunset) = (clock_time(&self.sunrise)?, clock_time(&self.sunset)?);
        if sunset - sunrise < 1.0 {
            return Err("sunset has to be at least an hour after sunrise".into());
        }
        Ok((sunrise, sunset))
    }

    /* The hour that the light stays at, or None while it follows the clock. */
    pub fn fixed_hour(&self) -> Option<f64> {
        clock_time(&self.hour).ok()
    }

    /*
     * Milliseconds that one frame may take. It is a share of the time between two
     * frames, because a card with little to do lowers its clock and then every
     * frame takes longer without costing more power.
     */
    pub fn frame_budget(&self, wallpaper_fps: u32) -> f64 {
        self.gpu_share.clamp(0.01, 1.0) * 1000.0 / f64::from(self.fps.min(wallpaper_fps).max(1))
    }

    /* The wallpaper and the palette of one screen at this hour, counted in hours since 1970. */
    pub fn choice(&self, screen: &str, unix_hours: u64) -> (&str, &str) {
        if let Some(own) = self.screens.iter().find(|choice| choice.name == screen) {
            return (&own.wallpaper, &own.palette);
        }
        if self.playlist.is_empty() {
            return (&self.wallpaper, &self.palette);
        }
        let turn = unix_hours / u64::from(self.change_hours.max(1));
        (&self.playlist[(turn % self.playlist.len() as u64) as usize], "")
    }
}

pub fn folder() -> PathBuf {
    if let Some(own) = env::var_os("SLOWLIGHT_HOME") {
        return own.into();
    }
    let home = || PathBuf::from(env::var_os("HOME").unwrap_or_else(|| ".".into()));
    if cfg!(target_os = "macos") {
        home().join("Library/Application Support/Slowlight")
    } else if cfg!(windows) {
        PathBuf::from(env::var_os("APPDATA").unwrap_or_else(|| ".".into())).join("Slowlight")
    } else {
        env::var_os("XDG_CONFIG_HOME").map_or_else(|| home().join(".config"), PathBuf::from).join("slowlight")
    }
}

pub fn file() -> PathBuf {
    folder().join("config.toml")
}

/* Changes top-level settings line by line and leaves the rest of the file as the user wrote it. */
pub fn change(text: &str, settings: &[(&str, String)]) -> String {
    let mut lines: Vec<String> = text.lines().map(String::from).collect();
    for (key, value) in settings {
        let line = format!("{key} = {value}");
        let end = lines.iter().position(|line| line.trim_start().starts_with('[')).unwrap_or(lines.len());
        let found = lines[..end].iter().position(|line| {
            line.trim_start().strip_prefix(key).is_some_and(|rest| rest.trim_start().starts_with('='))
        });
        match found {
            Some(at) => lines[at] = line,
            None => lines.insert(end, line),
        }
    }
    lines.join("\n") + "\n"
}

/* Gives one screen a wallpaper of its own, or with None the common one again. */
pub fn change_screen(text: &str, screen: &str, choice: Option<(&str, &str)>) -> Result<String, String> {
    let mut file: DocumentMut = text.parse().map_err(|e: toml_edit::TomlError| e.to_string())?;
    let list = file.entry("screen").or_insert(Item::ArrayOfTables(ArrayOfTables::new()));
    let list = list.as_array_of_tables_mut().ok_or("[[screen]] has to be a list of tables")?;
    list.retain(|table| table.get("name").and_then(Item::as_str) != Some(screen));
    if let Some((wallpaper, palette)) = choice {
        let mut table = Table::new();
        for (key, text) in [("name", screen), ("wallpaper", wallpaper), ("palette", palette)] {
            table.insert(key, value(text));
        }
        list.push(table);
    }
    if list.is_empty() {
        file.remove("screen");
    }
    Ok(file.to_string())
}

pub fn write_first() -> Result<PathBuf, String> {
    let path = file();
    if !path.exists() {
        fs::create_dir_all(folder()).map_err(|e| e.to_string())?;
        fs::write(&path, FIRST).map_err(|e| e.to_string())?;
    }
    Ok(path)
}

pub fn save(settings: &[(&str, String)]) -> Result<(), String> {
    rewrite(|text| Ok(change(text, settings)))
}

pub fn save_screen(screen: &str, choice: Option<(&str, &str)>) -> Result<(), String> {
    rewrite(|text| change_screen(text, screen, choice))
}

/* A change that would leave a file with a mistake in it is not written. */
fn rewrite(next: impl FnOnce(&str) -> Result<String, String>) -> Result<(), String> {
    let path = write_first()?;
    let text = next(&fs::read_to_string(&path).map_err(|e| e.to_string())?)?;
    Config::parse(&text)?;
    fs::write(&path, text).map_err(|e| e.to_string())
}

pub fn own_wallpapers() -> Vec<Result<Wallpaper, String>> {
    let Ok(entries) = fs::read_dir(folder().join("wallpapers")) else { return Vec::new() };
    let mut files: Vec<_> = entries.filter_map(|entry| Some(entry.ok()?.path())).collect();
    files.retain(|path| path.extension().is_some_and(|ending| ending == "wgsl"));
    files.sort();
    files.iter().map(|path| read(path)).collect()
}

pub fn read(path: &Path) -> Result<Wallpaper, String> {
    let id = path.file_stem().unwrap_or_default().to_string_lossy();
    let source = fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
    let wallpaper = Wallpaper::parse(&id, &source).map_err(|e| e.to_string())?;
    wallpaper.check().map_err(|e| e.to_string())?;
    Ok(wallpaper)
}

/* Finds a wallpaper by its id or by a path to a .wgsl file. */
pub fn find(name: &str) -> Result<Wallpaper, String> {
    if let Some(found) = built_in().iter().find(|wallpaper| wallpaper.id == name) {
        return Ok(found.clone());
    }
    if name.ends_with(".wgsl") {
        return read(Path::new(name));
    }
    let own = folder().join("wallpapers").join(format!("{name}.wgsl"));
    if own.exists() {
        return read(&own);
    }
    Err(format!("There is no wallpaper called {name:?}. `slowlight list` shows them all."))
}

pub fn pick<'a>(wallpaper: &'a Wallpaper, palette: &str) -> Result<&'a Palette, String> {
    if palette.is_empty() {
        return Ok(&wallpaper.palettes[0]);
    }
    wallpaper.palette(palette).ok_or_else(|| {
        let known: Vec<_> = wallpaper.palettes.iter().map(|palette| palette.id.as_str()).collect();
        format!("{} has no palette {palette:?}; it has {}", wallpaper.id, known.join(", "))
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_budget_is_a_share_of_the_time_between_frames() {
        let config = Config { fps: 24, gpu_share: 0.2, ..Config::default() };
        assert!((config.frame_budget(24) - 8.333).abs() < 0.001);
        assert!((config.frame_budget(12) - 16.667).abs() < 0.001);
        assert!((config.frame_budget(60) - 8.333).abs() < 0.001);
    }

    #[test]
    fn the_first_file_equals_the_defaults() {
        let first = Config::parse(FIRST).unwrap();
        assert_eq!(format!("{first:?}"), format!("{:?}", Config::default()));
    }

    #[test]
    fn a_change_keeps_comments_and_tables() {
        let text = "# mine\nwallpaper = \"ink\"\n\n[[screen]]\nname = \"DP-1\"\nwallpaper = \"rain\"\n";
        let next = change(text, &[("wallpaper", "\"dunes\"".into()), ("palette", "\"namib\"".into())]);
        assert!(next.starts_with("# mine\nwallpaper = \"dunes\"\n"));
        let config = Config::parse(&next).unwrap();
        assert_eq!((config.wallpaper.as_str(), config.palette.as_str()), ("dunes", "namib"));
        assert_eq!(config.screens[0].wallpaper, "rain");
    }

    #[test]
    fn a_screen_gets_its_own_wallpaper_and_gives_it_back() {
        let text = "# mine\nwallpaper = \"ink\" # why\n\n[[screen]]\nname = \"DP-1\"\nwallpaper = \"rain\"\n";
        let two = change_screen(text, "DP \"2\"", Some(("dunes", "namib"))).unwrap();
        assert!(two.starts_with("# mine\nwallpaper = \"ink\" # why\n"));
        let config = Config::parse(&two).unwrap();
        assert_eq!((config.choice("DP \"2\"", 0), config.choice("DP-1", 0)), (("dunes", "namib"), ("rain", "")));
        let again = change_screen(&two, "DP-1", Some(("pond", ""))).unwrap();
        assert_eq!(Config::parse(&again).unwrap().screens.len(), 2);
        let none = change_screen(&change_screen(&again, "DP-1", None).unwrap(), "DP \"2\"", None).unwrap();
        assert_eq!(Config::parse(&none).unwrap().choice("DP-1", 0).0, "ink");
        assert!(!none.contains("screen"));
    }

    #[test]
    fn the_light_follows_the_clock_unless_an_hour_is_set() {
        assert_eq!(Config::default().fixed_hour(), None);
        assert_eq!(Config::parse("hour = \"18:30\"").unwrap().fixed_hour(), Some(18.5));
    }

    #[test]
    fn a_misspelled_setting_is_an_error() {
        assert!(Config::parse("wallpapr = \"ink\"").unwrap_err().contains("wallpapr"));
    }

    #[test]
    fn wrong_times_are_errors() {
        for wrong in ["sunrise = \"25:00\"", "hour = \"noon\"", "sunset = \"evening\"", "sunset = \"06:40\""] {
            assert!(Config::parse(wrong).is_err(), "{wrong}");
        }
    }

    #[test]
    fn a_screen_and_a_playlist_have_their_turn() {
        let text = "playlist = [\"ink\", \"rain\"]\nchange_hours = 2\n[[screen]]\nname = \"B\"\nwallpaper = \"pines\"";
        let config = Config::parse(text).unwrap();
        assert_eq!(config.choice("A", 0).0, "ink");
        assert_eq!(config.choice("A", 3).0, "rain");
        assert_eq!(config.choice("A", 4).0, "ink");
        assert_eq!(config.choice("B", 3).0, "pines");
    }
}
