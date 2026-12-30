/* One WGSL file is one wallpaper: a header with its settings, then `paint` and maybe `bake`. */

use crate::{ENTRY, ENTRY_BAKE, LIB, Palette};
use naga::valid::{Capabilities, ValidationFlags, Validator};
use serde::{Deserialize, Serialize};
use std::{fmt, sync::OnceLock};

include!(concat!(env!("OUT_DIR"), "/wallpapers.rs"));

#[derive(Clone, Debug, Serialize)]
pub struct Wallpaper {
    pub id: String,
    pub title: String,
    pub summary: String,
    pub bake: bool,
    pub fps: u32,
    pub palettes: Vec<Palette>,
    pub source: String,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Header {
    title: String,
    summary: String,
    #[serde(default)]
    bake: bool,
    #[serde(default = "usual_fps")]
    fps: u32,
    #[serde(rename = "palette")]
    palettes: Vec<Palette>,
}

fn usual_fps() -> u32 {
    24
}

#[derive(Debug)]
pub struct Problem(pub String);

impl fmt::Display for Problem {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        f.write_str(&self.0)
    }
}

impl std::error::Error for Problem {}

impl Wallpaper {
    pub fn parse(id: &str, source: &str) -> Result<Self, Problem> {
        let source = source.replace("\r\n", "\n");
        let header = source
            .split_once("/*")
            .and_then(|(_, rest)| rest.split_once("*/"))
            .and_then(|(comment, _)| comment.split_once("\n---\n"))
            .map(|(_, settings)| settings)
            .ok_or_else(|| Problem(format!("{id}: the first comment needs a line with --- and settings under it")))?;
        let header: Header = toml::from_str(header).map_err(|e| Problem(format!("{id}: {e}")))?;
        if header.palettes.is_empty() {
            return Err(Problem(format!("{id}: at least one [[palette]] is needed")));
        }
        Ok(Self {
            id: id.into(),
            title: header.title,
            summary: header.summary,
            bake: header.bake,
            fps: header.fps.clamp(1, 60),
            palettes: header.palettes,
            source,
        })
    }

    pub fn code(&self) -> String {
        let bake = if self.bake { ENTRY_BAKE } else { "" };
        [LIB, &self.source, ENTRY, bake].join("\n")
    }

    /* Reads the shader the way the graphics driver will, and reports lines of the author's file. */
    pub fn check(&self) -> Result<(naga::Module, naga::valid::ModuleInfo), Problem> {
        let code = self.code();
        let before = LIB.lines().count() + usize::from(LIB.ends_with('\n'));
        let module = naga::front::wgsl::parse_str(&code).map_err(|e| {
            let line = e.location(&code).map_or(0, |at| at.line_number as usize);
            Problem(format!("{}: line {}: {}", self.id, line.saturating_sub(before), e.message()))
        })?;
        let info = Validator::new(ValidationFlags::all(), Capabilities::empty())
            .validate(&module)
            .map_err(|e| Problem(format!("{}: {}", self.id, e.emit_to_string(&code))))?;
        Ok((module, info))
    }

    pub fn palette(&self, id: &str) -> Option<&Palette> {
        self.palettes.iter().find(|palette| palette.id == id)
    }
}

pub fn built_in() -> &'static [Wallpaper] {
    static ALL: OnceLock<Vec<Wallpaper>> = OnceLock::new();
    ALL.get_or_init(|| {
        FILES.iter().map(|(id, source)| Wallpaper::parse(id, source).unwrap_or_else(|e| panic!("{e}"))).collect()
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::HashSet;

    #[test]
    fn every_wallpaper_is_complete() {
        let folder = std::fs::read_dir(concat!(env!("CARGO_MANIFEST_DIR"), "/../../wallpapers")).unwrap();
        let files = folder.filter(|file| file.as_ref().unwrap().path().extension().is_some_and(|e| e == "wgsl"));
        assert_eq!(built_in().len(), files.count());
        for wallpaper in built_in() {
            assert!((3..=4).contains(&wallpaper.palettes.len()), "{}", wallpaper.id);
            assert!(wallpaper.summary.len() <= 110, "{}", wallpaper.id);
            assert!((10..=30).contains(&wallpaper.fps), "{}", wallpaper.id);
            let ids: HashSet<_> = wallpaper.palettes.iter().map(|p| &p.id).collect();
            assert_eq!(ids.len(), wallpaper.palettes.len(), "{}", wallpaper.id);
        }
    }

    #[test]
    fn every_shader_is_valid() {
        for wallpaper in built_in() {
            wallpaper.check().unwrap_or_else(|e| panic!("{e}"));
        }
    }

    #[test]
    fn a_mistake_is_reported_with_the_line_of_the_file() {
        let good = &built_in()[0].source;
        let line = good.lines().count() + 1;
        let bad = format!("{good}fn broken() -> f32 {{ return nothing; }}\n");
        let error = Wallpaper::parse("bad", &bad).unwrap().check().unwrap_err().to_string();
        assert!(error.contains(&format!("line {line}:")), "{error}");
    }

    #[test]
    fn a_missing_header_is_explained() {
        let error = Wallpaper::parse("bare", "fn paint() {}").unwrap_err().to_string();
        assert!(error.contains("---"), "{error}");
    }
}
