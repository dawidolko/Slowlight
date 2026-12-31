/* Puts the picture of every wallpaper into the window. They are the same files that the README shows. */

use std::{env, fmt::Write, fs, path::Path};

fn main() {
    let root = Path::new(&env::var("CARGO_MANIFEST_DIR").unwrap()).join("../..").canonicalize().unwrap();
    println!("cargo:rerun-if-changed={}", root.join("wallpapers").display());
    let mut list = String::from("pub const PICTURES: &[(&str, &[u8])] = &[\n");
    for entry in fs::read_dir(root.join("wallpapers")).expect("the wallpapers folder") {
        let path = entry.unwrap().path();
        if path.extension().is_none_or(|ending| ending != "wgsl") {
            continue;
        }
        let id = path.file_stem().unwrap().to_string_lossy();
        let picture = root.join("docs/readme").join(format!("{id}.webp"));
        assert!(picture.exists(), "{} is missing", picture.display());
        println!("cargo:rerun-if-changed={}", picture.display());
        writeln!(list, "    ({id:?}, include_bytes!({picture:?})),").unwrap();
    }
    list.push_str("];\n");
    fs::write(Path::new(&env::var("OUT_DIR").unwrap()).join("pictures.rs"), list).unwrap();
}
