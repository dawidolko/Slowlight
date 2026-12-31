/* The texts of the window. Each language is one file with the same keys; a missing or extra key fails the tests. */

use serde::Deserialize;
use slowlight_settings::config::Language;
use std::sync::OnceLock;

macro_rules! words {
    ($($key:ident)*) => {
        #[derive(Debug, Deserialize)]
        #[serde(deny_unknown_fields)]
        pub struct Words { $(pub $key: String,)* }
    };
}

words! {
    wallpapers settings running resting not_running pause resume start stop use_it in_use colours screen every_screen
    drawing moods all own nature sky water city r#abstract minimal light follow follow_note fixed sunrise sunset
    battery battery_still battery_still_note battery_slow battery_run rest covered covered_note system autostart
    language file missing open next quit
}

pub fn words(language: Language) -> &'static Words {
    static ALL: OnceLock<[Words; 2]> = OnceLock::new();
    let read = |text| toml::from_str(text).expect("a language file with every key");
    let all = ALL.get_or_init(|| [read(include_str!("../words/en.toml")), read(include_str!("../words/pl.toml"))]);
    match language {
        Language::En => &all[0],
        Language::Pl => &all[1],
    }
}

impl Words {
    pub fn mood(&self, id: &str) -> &str {
        match id {
            "nature" => &self.nature,
            "sky" => &self.sky,
            "water" => &self.water,
            "city" => &self.city,
            "abstract" => &self.r#abstract,
            "minimal" => &self.minimal,
            "own" => &self.own,
            _ => &self.all,
        }
    }
}
