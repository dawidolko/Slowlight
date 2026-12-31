/* The wallpapers as the window shows them: in the order of the website, with a picture each, then the user's own. */

use crate::desk::decode;
use eframe::egui::{Context, TextureHandle, TextureOptions};
use serde::Deserialize;
use slowlight_scenes::{Wallpaper, built_in};
use slowlight_settings::config::{Language, own_wallpapers};

include!(concat!(env!("OUT_DIR"), "/pictures.rs"));

#[derive(Deserialize)]
struct About {
    id: String,
    moods: Vec<String>,
    hour: f64,
    pl: String,
}

pub struct Scene {
    pub wallpaper: Wallpaper,
    pub moods: Vec<String>,
    pub best_hour: f64,
    pl: Option<String>,
    picture: Option<&'static [u8]>,
    texture: Option<TextureHandle>,
}

impl Scene {
    pub fn summary(&self, language: Language) -> &str {
        match (language, &self.pl) {
            (Language::Pl, Some(text)) => text,
            _ => &self.wallpaper.summary,
        }
    }

    /* Decoded when it first comes into view, so opening the window does not wait for all of them. */
    pub fn texture(&mut self, context: &Context) -> Option<&TextureHandle> {
        if let (None, Some(bytes)) = (&self.texture, self.picture) {
            match decode(bytes) {
                Ok(image) => {
                    self.texture = Some(context.load_texture(&self.wallpaper.id, image, TextureOptions::LINEAR));
                }
                Err(_) => self.picture = None,
            }
        }
        self.texture.as_ref()
    }
}

pub fn all() -> Vec<Scene> {
    let about: Vec<About> = serde_json::from_str(include_str!("../scenes.json")).expect("scenes.json is written by us");
    let listed = about.into_iter().filter_map(|about| {
        let wallpaper = built_in().iter().find(|wallpaper| wallpaper.id == about.id)?.clone();
        let picture = PICTURES.iter().find(|(id, _)| *id == about.id).map(|(_, bytes)| *bytes);
        Some(Scene { wallpaper, moods: about.moods, best_hour: about.hour, pl: Some(about.pl), picture, texture: None })
    });
    let own = own_wallpapers().into_iter().flatten().map(|wallpaper| Scene {
        wallpaper,
        moods: vec!["own".into()],
        best_hour: 12.0,
        pl: None,
        picture: None,
        texture: None,
    });
    listed.chain(own).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_wallpaper_has_a_picture_and_a_polish_text() {
        let scenes = all();
        for wallpaper in built_in() {
            let scene = scenes.iter().find(|scene| scene.wallpaper.id == wallpaper.id);
            let scene = scene.unwrap_or_else(|| panic!("{} is not in scenes.json", wallpaper.id));
            assert!(decode(scene.picture.unwrap()).is_ok(), "{}", wallpaper.id);
            assert_ne!(scene.summary(Language::Pl), scene.summary(Language::En));
            assert!(!scene.moods.is_empty() && (0.0..24.0).contains(&scene.best_hour));
        }
    }
}
