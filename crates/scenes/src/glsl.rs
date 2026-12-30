/* WebGL2 has no WGSL, so naga writes the same shaders as GLSL ES 3.00 at build time. */

use crate::{PRESENT, Problem, Wallpaper};
use naga::{
    ShaderStage,
    back::glsl::{Options, PipelineOptions, Version, Writer, WriterFlags},
    proc::BoundsCheckPolicies,
    valid::{Capabilities, ModuleInfo, ValidationFlags, Validator},
};
use serde::Serialize;
use std::collections::BTreeMap;

#[derive(Serialize)]
pub struct Program {
    pub vertex: String,
    pub fragment: String,
    pub uniforms: Vec<String>,
    pub textures: BTreeMap<String, u32>,
}

#[derive(Serialize)]
pub struct Programs {
    pub scene: Program,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub bake: Option<Program>,
}

/* The text, the names of its uniform blocks and the unit of each texture. */
type Stage = (String, Vec<String>, BTreeMap<String, u32>);

/* A texture is written upside down in WebGL, so `flip` is on for every pass but the last. */
fn stage(
    module: &naga::Module,
    info: &ModuleInfo,
    stage: ShaderStage,
    entry: &str,
    flip: bool,
) -> Result<Stage, Problem> {
    let options = Options {
        version: Version::Embedded { version: 300, is_webgl: true },
        writer_flags: if flip { WriterFlags::ADJUST_COORDINATE_SPACE } else { WriterFlags::empty() },
        ..Options::default()
    };
    let pipeline = PipelineOptions { shader_stage: stage, entry_point: entry.into(), multiview: None };
    let mut text = String::new();
    let fail = |e: naga::back::glsl::Error| Problem(format!("{entry}: {e}"));
    let reflection = Writer::new(&mut text, module, info, &options, &pipeline, BoundsCheckPolicies::default())
        .map_err(fail)?
        .write()
        .map_err(fail)?;
    let mut uniforms: Vec<_> = reflection.uniforms.values().cloned().collect();
    uniforms.sort();
    let textures = reflection
        .texture_mapping
        .iter()
        .map(|(name, map)| {
            let binding = module.global_variables[map.texture].binding.map_or(0, |b| b.binding);
            (name.clone(), binding - 1)
        })
        .collect();
    Ok((text, uniforms, textures))
}

fn program(module: &naga::Module, info: &ModuleInfo, fragment: &str, flip: bool) -> Result<Program, Problem> {
    let (vertex, mut uniforms, _) = stage(module, info, ShaderStage::Vertex, "screen", flip)?;
    let (fragment, more, textures) = stage(module, info, ShaderStage::Fragment, fragment, flip)?;
    uniforms.extend(more);
    uniforms.dedup();
    Ok(Program { vertex, fragment, uniforms, textures })
}

pub fn programs(wallpaper: &Wallpaper) -> Result<Programs, Problem> {
    let (module, info) = wallpaper.check()?;
    Ok(Programs {
        scene: program(&module, &info, "scene", true)?,
        bake: if wallpaper.bake { Some(program(&module, &info, "still_layer", true)?) } else { None },
    })
}

pub fn present() -> Result<Program, Problem> {
    let module = naga::front::wgsl::parse_str(PRESENT).map_err(|e| Problem(e.emit_to_string(PRESENT)))?;
    let info = Validator::new(ValidationFlags::all(), Capabilities::empty())
        .validate(&module)
        .map_err(|e| Problem(e.emit_to_string(PRESENT)))?;
    program(&module, &info, "finish", false)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_wallpaper_has_a_webgl_version() {
        for wallpaper in crate::built_in() {
            let programs = programs(wallpaper).unwrap_or_else(|e| panic!("{e}"));
            assert!(programs.scene.fragment.starts_with("#version 300 es"));
            assert_eq!(programs.bake.is_some(), wallpaper.bake);
            assert_eq!(!programs.scene.textures.is_empty(), wallpaper.bake, "{}", wallpaper.id);
        }
        assert_eq!(present().unwrap().textures.len(), 2);
    }
}
