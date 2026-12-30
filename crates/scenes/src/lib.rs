/* What a wallpaper is, without a window or a graphics card: settings, colours, time and shader text. */

pub mod clock;
pub mod glsl;
pub mod palette;
pub mod wallpaper;

pub use clock::Sun;
pub use palette::Palette;
pub use wallpaper::{Problem, Wallpaper, built_in};

pub const LIB: &str = include_str!("../../../shaders/lib.wgsl");
pub const ENTRY: &str = include_str!("../../../shaders/entry.wgsl");
pub const ENTRY_BAKE: &str = include_str!("../../../shaders/entry_bake.wgsl");
pub const PRESENT: &str = include_str!("../../../shaders/present.wgsl");
