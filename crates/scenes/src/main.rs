/* Writes what the website and the web package need: one JSON with every wallpaper and its GLSL. */

use serde_json::json;
use slowlight_scenes::{ENTRY, ENTRY_BAKE, LIB, PRESENT, built_in, clock, glsl};
use std::{env, fs, path::PathBuf};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let out = PathBuf::from(env::args().nth(1).ok_or("usage: slowlight-scenes <folder>")?);
    fs::create_dir_all(&out)?;
    let mut wallpapers = Vec::new();
    for wallpaper in built_in() {
        let mut entry = serde_json::to_value(wallpaper)?;
        entry["glsl"] = serde_json::to_value(glsl::programs(wallpaper)?)?;
        fs::write(out.join(format!("{}.json", wallpaper.id)), entry.to_string())?;
        entry.as_object_mut().unwrap().retain(|key, _| key != "glsl" && key != "source");
        wallpapers.push(entry);
    }
    fs::write(out.join("index.json"), serde_json::to_string_pretty(&wallpapers)?)?;
    let shaders = json!({
        "lib": LIB, "entry": ENTRY, "bake": ENTRY_BAKE, "present": PRESENT,
        "glsl": { "present": glsl::present()? },
    });
    fs::write(out.join("shaders.json"), shaders.to_string())?;
    fs::write(out.join("clock.json"), serde_json::to_string_pretty(&samples())?)?;
    println!("{} wallpapers written to {}", wallpapers.len(), out.display());
    Ok(())
}

/* Values that web/clock.js has to repeat, checked by tests/clock.test.mjs. */
fn samples() -> serde_json::Value {
    let palette = &built_in()[0].palettes[0];
    let hours = [0.0, 3.5, 6.4, 6.6, 7.7, 9.0, 13.25, 18.9, 19.9, 20.4, 21.6, 23.99];
    let rows: Vec<_> = hours
        .iter()
        .map(|&hour| {
            let sun = clock::sun(hour, 6.5, 20.0);
            json!({
                "hour": hour, "x": sun.x, "elevation": sun.elevation,
                "day": sun.day, "dusk": sun.dusk, "night": sun.night,
                "tones": palette.tones(&sun),
            })
        })
        .collect();
    json!({
        "palette": palette, "rows": rows,
        "earth": { "unix": 1_798_632_000, "angle": clock::earth_rotation(1_798_632_000.0) },
    })
}
