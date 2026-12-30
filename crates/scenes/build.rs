/* Puts every file of wallpapers/ into the binary, so a new wallpaper needs no list to edit. */

use std::{env, fmt::Write, fs, path::Path};

fn main() {
    let folder = Path::new(&env::var("CARGO_MANIFEST_DIR").unwrap()).join("../../wallpapers");
    println!("cargo:rerun-if-changed={}", folder.display());
    let mut files: Vec<_> = fs::read_dir(&folder)
        .expect("the wallpapers folder")
        .filter_map(|entry| entry.ok().map(|entry| entry.path()))
        .filter(|path| path.extension().is_some_and(|ending| ending == "wgsl"))
        .collect();
    files.sort();
    let mut list = String::from("pub const FILES: &[(&str, &str)] = &[\n");
    for path in files {
        let id = path.file_stem().unwrap().to_string_lossy();
        let full = path.canonicalize().unwrap();
        writeln!(list, "    ({id:?}, include_str!({full:?})),").unwrap();
    }
    list.push_str("];\n");
    let out = Path::new(&env::var("OUT_DIR").unwrap()).join("wallpapers.rs");
    fs::write(out, list).unwrap();
}
