/* `run --report file.json`: what this run really did, for tests and for honest numbers in the docs. */

use crate::{Options, gpu::Gpu, screen::Screen};
use serde_json::json;
use std::fs;

pub fn write<'a>(options: &Options, gpu: &Gpu, screens: impl Iterator<Item = &'a Screen>) -> Result<(), String> {
    let Some(path) = &options.report else { return Ok(()) };
    let screens: Vec<_> = screens
        .map(|screen| {
            let tally = screen.tally;
            let mean = |sum: f64, count: u64| (count > 0).then_some(sum / count as f64);
            json!({
                "name": screen.name,
                "frames": tally.frames,
                "scale": screen.scale(),
                "cpu_ms_per_frame": mean(tally.cpu_ms, tally.frames),
                "gpu_ms_per_frame": mean(tally.gpu_ms, tally.measured),
                "gpu_frames_measured": tally.measured,
                "stopped_seconds": screen.stopped().as_secs_f64(),
            })
        })
        .collect();
    let report = json!({
        "version": env!("CARGO_PKG_VERSION"),
        "system": std::env::consts::OS,
        "architecture": std::env::consts::ARCH,
        "graphics": gpu.describe(),
        "seconds": options.seconds,
        "screens": screens,
    });
    let text = serde_json::to_string_pretty(&report).map_err(|e| e.to_string())?;
    fs::write(path, text + "\n").map_err(|e| format!("{}: {e}", path.display()))
}
