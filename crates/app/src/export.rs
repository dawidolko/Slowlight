/* Everything that is saved to a file: stills, the timed set for GNOME and a page for web wallpaper apps. */

use crate::{
    config,
    gpu::{self, Gpu},
    moment::Moment,
    painter::{Look, Painter},
};
use slowlight_scenes::{Palette, Wallpaper, glsl};
use std::{
    fmt::Write as _,
    fs,
    io::BufWriter,
    path::{Path, PathBuf},
};
use wgpu::*;

const PICTURE: TextureFormat = TextureFormat::Rgba8Unorm;

pub struct Shot<'a> {
    pub palette: &'a Palette,
    pub size: (u32, u32),
    pub moment: Moment,
    pub daylight: (f64, f64),
}

/* A still has the time for four samples a pixel, as long as the larger picture fits the card and its memory. */
fn fine((width, height): (u32, u32), limit: u32) -> bool {
    width.max(height) <= limit / 2 && u64::from(width) * u64::from(height) <= 3840 * 2160
}

pub struct Studio {
    gpu: Gpu,
    painter: Painter,
}

impl Studio {
    pub fn new(wallpaper: &Wallpaper) -> Result<Self, String> {
        let gpu = Gpu::new(gpu::instance(None), None)?;
        let painter = Painter::new(&gpu, wallpaper, PICTURE);
        Ok(Self { gpu, painter })
    }

    pub fn describe(&self) -> String {
        self.gpu.describe()
    }

    pub fn pixels(&mut self, shot: &Shot) -> Result<Vec<u8>, String> {
        let (width, height) = shot.size;
        let limit = self.gpu.device.limits().max_texture_dimension_2d;
        if width.max(height) > limit || width.min(height) < 16 {
            return Err(format!("{width}x{height} is outside 16 to {limit} pixels"));
        }
        let picture = self.gpu.texture(shot.size, PICTURE, TextureUsages::COPY_SRC);
        let look = Look {
            palette: shot.palette,
            sunrise: shot.daylight.0,
            sunset: shot.daylight.1,
            ratio: (f64::from(height.min(width)) / 900.0).max(0.5),
            moment: shot.moment,
        };
        let view = picture.create_view(&Default::default());
        let scale = if fine(shot.size, limit) { 2.0 } else { 1.0 };
        self.painter.draw(&self.gpu, &view, shot.size, scale, &look, true);
        let row = (width * 4).next_multiple_of(COPY_BYTES_PER_ROW_ALIGNMENT);
        let buffer = self.gpu.device.create_buffer(&BufferDescriptor {
            label: None,
            size: u64::from(row) * u64::from(height),
            usage: BufferUsages::COPY_DST | BufferUsages::MAP_READ,
            mapped_at_creation: false,
        });
        let mut encoder = self.gpu.device.create_command_encoder(&Default::default());
        encoder.copy_texture_to_buffer(
            picture.as_image_copy(),
            TexelCopyBufferInfo {
                buffer: &buffer,
                layout: TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(row), rows_per_image: None },
            },
            picture.size(),
        );
        self.gpu.queue.submit([encoder.finish()]);
        buffer.map_async(MapMode::Read, .., |_| {});
        self.gpu.device.poll(PollType::wait_indefinitely()).map_err(|e| e.to_string())?;
        let mapped = buffer.get_mapped_range(..).map_err(|e| format!("{e:?}"))?;
        let mut pixels = Vec::with_capacity((width * height * 4) as usize);
        for line in mapped.chunks(row as usize) {
            pixels.extend_from_slice(&line[..(width * 4) as usize]);
        }
        Ok(pixels)
    }

    pub fn save(&mut self, shot: &Shot, path: &Path) -> Result<(), String> {
        let mut pixels = self.pixels(shot)?;
        let (width, height) = shot.size;
        let fail = |e: &dyn std::fmt::Display| format!("{}: {e}", path.display());
        if let Some(folder) = path.parent().filter(|folder| !folder.as_os_str().is_empty()) {
            fs::create_dir_all(folder).map_err(|e| fail(&e))?;
        }
        let ending = path.extension().unwrap_or_default().to_string_lossy().to_lowercase();
        match ending.as_str() {
            "jpg" | "jpeg" => {
                let (w, h) = (width.try_into(), height.try_into());
                let (Ok(w), Ok(h)) = (w, h) else { return Err("a JPEG has at most 65535 pixels a side".into()) };
                let mut encoder = jpeg_encoder::Encoder::new_file(path, 93).map_err(|e| fail(&e))?;
                encoder.set_sampling_factor(jpeg_encoder::SamplingFactor::R_4_4_4);
                encoder.encode(&pixels, w, h, jpeg_encoder::ColorType::Rgba).map_err(|e| fail(&e))
            }
            "png" => {
                let mut kept = 0;
                for i in (0..pixels.len()).filter(|i| i % 4 != 3) {
                    pixels[kept] = pixels[i];
                    kept += 1;
                }
                pixels.truncate(kept);
                let file = BufWriter::new(fs::File::create(path).map_err(|e| fail(&e))?);
                let mut encoder = png::Encoder::new(file, width, height);
                encoder.set_color(png::ColorType::Rgb);
                encoder.set_source_srgb(png::SrgbRenderingIntent::Perceptual);
                encoder.write_header().and_then(|mut out| out.write_image_data(&pixels)).map_err(|e| fail(&e))
            }
            _ => Err(fail(&"the name has to end with .png or .jpg")),
        }
    }
}

/* Twenty-four stills and the XML that GNOME Shell blends them with, one hour each. */
pub fn gnome(
    wallpaper: &Wallpaper,
    palette: &Palette,
    size: (u32, u32),
    daylight: (f64, f64),
    out: &Path,
    mut told: impl FnMut(u32),
) -> Result<(PathBuf, PathBuf), String> {
    fs::create_dir_all(out).map_err(|e| format!("{}: {e}", out.display()))?;
    let out = out.canonicalize().map_err(|e| e.to_string())?;
    let mut studio = Studio::new(wallpaper)?;
    let name = format!("{}-{}", wallpaper.id, palette.id);
    let picture = |hour: u32| out.join(format!("{name}-{:02}.jpg", hour % 24));
    for hour in 0..24 {
        let moment = Moment::at_hour(f64::from(hour));
        studio.save(&Shot { palette, size, moment, daylight }, &picture(hour))?;
        told(hour + 1);
    }
    let timed = out.join(format!("{name}.xml"));
    fs::write(&timed, gnome_timing(&picture)).map_err(|e| e.to_string())?;
    let entry = out.join(format!("{name}-properties.xml"));
    fs::write(&entry, gnome_entry(&format!("Slowlight {}, {}", wallpaper.title, palette.title), &timed))
        .map_err(|e| e.to_string())?;
    Ok((timed, entry))
}

fn escape(text: &str) -> String {
    text.replace('&', "&amp;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
        .replace('"', "&quot;")
        .replace('\'', "&#39;")
}

fn gnome_timing(picture: &dyn Fn(u32) -> PathBuf) -> String {
    let mut xml = String::from(
        "<background>\n  <starttime>\n    <year>2026</year><month>1</month><day>1</day>\n    \
         <hour>0</hour><minute>0</minute><second>0</second>\n  </starttime>\n",
    );
    for hour in 0..24 {
        let (this, next) = (picture(hour), picture(hour + 1));
        let (this, next) = (escape(&this.to_string_lossy()), escape(&next.to_string_lossy()));
        write!(
            xml,
            "  <static><duration>1800</duration><file>{this}</file></static>\n  \
             <transition type=\"overlay\"><duration>1800</duration><from>{this}</from><to>{next}</to></transition>\n"
        )
        .expect("writing to a string");
    }
    xml + "</background>\n"
}

fn gnome_entry(name: &str, timed: &Path) -> String {
    format!(
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE wallpapers SYSTEM \"gnome-wp-list.dtd\">\n<wallpapers>\n  \
         <wallpaper deleted=\"false\">\n    <name>{}</name>\n    <filename>{}</filename>\n    \
         <options>zoom</options>\n    <shade_type>solid</shade_type>\n  </wallpaper>\n</wallpapers>\n",
        escape(name),
        escape(&timed.to_string_lossy())
    )
}

/* Joins the modules of web/ into one script, because a page opened from a file cannot import others. */
fn script() -> String {
    const MODULES: [&str; 3] = [
        include_str!("../../../web/clock.js"),
        include_str!("../../../web/player.js"),
        include_str!("../../../web/page.js"),
    ];
    let mut text = String::new();
    for line in MODULES.iter().flat_map(|module| module.lines()) {
        if !line.starts_with("import ") {
            text.push_str(line.strip_prefix("export ").unwrap_or(line));
            text.push('\n');
        }
    }
    text
}

/* In JSON a `<` can only be inside a string, where its escape means the same and cannot close the script. */
fn web_page(title: &str, data: &serde_json::Value) -> String {
    let (title, data) = (escape(title), data.to_string().replace('<', "\\u003c"));
    format!(
        "<!doctype html>\n<html lang=\"en\">\n<meta charset=\"utf-8\">\n\
         <meta name=\"viewport\" content=\"width=device-width\">\n<title>{title}, a Slowlight wallpaper</title>\n\
         <style>html,body{{margin:0;height:100%;overflow:hidden;background:#000 url(preview.jpg) center/cover}}\
         canvas{{display:block;width:100vw;height:100vh}}canvas[hidden]{{display:none}}</style>\n\
         <canvas hidden role=\"img\" aria-label=\"{title}\"></canvas>\n\
         <script type=\"application/json\" id=\"slowlight\">{data}</script>\n<script type=\"module\">\n{}</script>\n",
        script()
    )
}

pub fn web(wallpaper: &Wallpaper, palette: &Palette, daylight: (f64, f64), out: &Path) -> Result<PathBuf, String> {
    let write = |name: &str, text: String| {
        let path = out.join(name);
        fs::write(&path, text).map(|()| path).map_err(|e| format!("{name}: {e}"))
    };
    let mut studio = Studio::new(wallpaper)?;
    let moment = Moment::at_hour(10.0);
    studio.save(&Shot { palette, size: (1920, 1080), moment, daylight }, &out.join("preview.jpg"))?;

    let mut entry = serde_json::to_value(wallpaper).map_err(|e| e.to_string())?;
    let programs = glsl::programs(wallpaper).map_err(|e| e.to_string())?;
    entry["glsl"] = serde_json::to_value(programs).map_err(|e| e.to_string())?;
    let chosen = wallpaper.palettes.iter().position(|one| one.id == palette.id).unwrap_or(0);
    let data = serde_json::json!({
        "wallpaper": entry,
        "palette": chosen,
        "shaders": {
            "lib": slowlight_scenes::LIB,
            "entry": slowlight_scenes::ENTRY,
            "bake": slowlight_scenes::ENTRY_BAKE,
            "present": slowlight_scenes::PRESENT,
            "glsl": { "present": glsl::present().map_err(|e| e.to_string())? },
        },
    });
    let titles: Vec<_> = wallpaper.palettes.iter().map(|palette| &palette.title).collect();
    let about = serde_json::json!({
        "AppVersion": "2.0.0.0", "Title": format!("Slowlight {}", wallpaper.title), "Thumbnail": "preview.jpg",
        "Preview": "preview.jpg", "Desc": wallpaper.summary, "Author": "Slowlight contributors", "License": "MIT",
        "Contact": "https://slowlight.dawidolko.pl", "Type": 1, "FileName": "index.html", "Arguments": "",
        "IsAbsolutePath": false,
    });
    let knobs = serde_json::json!({
        "palette": { "type": "dropdown", "text": "Palette", "value": chosen, "items": titles },
        "fps": { "type": "slider", "text": "Frames a second", "min": 5, "max": 30, "step": 1, "value": wallpaper.fps },
        "scale": { "type": "slider", "text": "Picture size, %", "min": 35, "max": 100, "step": 5, "value": 75 },
    });
    let pretty = |value| serde_json::to_string_pretty(&value).map_err(|e| e.to_string());
    write("LivelyInfo.json", pretty(about)?)?;
    write("LivelyProperties.json", pretty(knobs)?)?;
    write("index.html", web_page(&wallpaper.title, &data))
}

pub fn default_picture(wallpaper: &Wallpaper, palette: &Palette, size: (u32, u32)) -> PathBuf {
    PathBuf::from(format!("slowlight-{}-{}-{}x{}.png", wallpaper.id, palette.id, size.0, size.1))
}

pub fn gnome_folder(wallpaper: &Wallpaper) -> PathBuf {
    let data = std::env::var_os("XDG_DATA_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from(std::env::var_os("HOME").unwrap_or_else(|| ".".into())).join(".local/share"));
    if cfg!(target_os = "linux") {
        data.join("backgrounds/slowlight").join(&wallpaper.id)
    } else {
        config::folder().join("gnome").join(&wallpaper.id)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn stills_up_to_4k_get_four_samples_a_pixel() {
        assert!(fine((3840, 2160), 16384));
        assert!(fine((1290, 2796), 8192));
        assert!(!fine((5120, 2880), 16384));
        assert!(!fine((3840, 2160), 4096));
    }

    #[test]
    fn the_gnome_day_has_exactly_24_hours() {
        let xml = gnome_timing(&|hour| format!("/a & b/{:02}.jpg", hour % 24).into());
        let total: u32 =
            xml.split("<duration>").skip(1).map(|rest| rest.split('<').next().unwrap().parse::<u32>().unwrap()).sum();
        assert_eq!(total, 86_400);
        assert!(xml.contains("<to>/a &amp; b/00.jpg</to>"));
        assert!(!xml.contains("24.jpg"));
    }

    #[test]
    fn the_joined_script_has_no_imports_left() {
        let script = script();
        assert!(script.contains("async function createPlayer"));
        assert!(!script.lines().any(|line| line.starts_with("import ") || line.starts_with("export ")));
    }

    #[test]
    fn a_title_with_quotes_stays_inside_its_attribute() {
        let title = "Say \"hi\" onclick=\"alert(1)\" 'now' <b>";
        let page = web_page(title, &serde_json::json!({ "title": "</script><!--<script>" }));
        let safe = "Say &quot;hi&quot; onclick=&quot;alert(1)&quot; &#39;now&#39; &lt;b&gt;";
        assert!(page.contains(&format!("<canvas hidden role=\"img\" aria-label=\"{safe}\"></canvas>")));
        assert!(page.contains(&format!("<title>{safe}, a Slowlight wallpaper</title>")));
        assert!(!page.contains("onclick=\""));
        assert_eq!(page.matches("<script").count(), 2);
        assert_eq!(page.matches("</script>").count(), 2);
    }
}
