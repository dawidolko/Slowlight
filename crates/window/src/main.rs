/*
 * The window of Slowlight and its icon beside the clock.
 *
 *   slowlight-window          the window, and the icon if it is not there yet
 *   slowlight-window tray     only the icon
 *   slowlight-window session  the icon and the wallpaper, for the start of a session
 */

#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

mod desk;
mod gallery;
mod look;
mod scenes;
mod tray;
mod widgets;
mod words;

use desk::{Computer, Desk};
use eframe::egui::{IconData, ViewportBuilder};
use slowlight_settings::{config, control};
use std::{
    process::{Command, ExitCode, Stdio},
    sync::Arc,
};

fn window(computer: Computer) -> Result<(), String> {
    let Some(_only) = control::hold("window.lock") else { return control::ask("show") };
    control::asked("show");
    let icon = image::load_from_memory(include_bytes!("../icons/app.png")).map_err(|e| e.to_string())?.into_rgba8();
    let icon = IconData { width: icon.width(), height: icon.height(), rgba: icon.into_raw() };
    let options = eframe::NativeOptions {
        viewport: ViewportBuilder::default()
            .with_title("Slowlight")
            .with_app_id("pl.dawidolko.slowlight")
            .with_inner_size([1120.0, 740.0])
            .with_min_inner_size([720.0, 480.0])
            .with_clamp_size_to_monitor_size(true)
            .with_icon(icon),
        centered: true,
        ..Default::default()
    };
    let create = |about: &eframe::CreationContext| {
        Ok(Box::new(gallery::Gallery::new(&about.egui_ctx, Arc::new(computer))) as Box<dyn eframe::App>)
    };
    eframe::run_native("Slowlight", options, Box::new(create)).map_err(|e| e.to_string())
}

fn icon(computer: Computer) -> Result<(), String> {
    let Some(_only) = control::hold("tray.lock") else { return Ok(()) };
    tray::run(computer)
}

fn both(computer: Computer) -> Result<(), String> {
    if let Some(free) = control::hold("tray.lock") {
        drop(free);
        let mut command = Command::new(computer.window());
        command.arg("tray").stdin(Stdio::null()).stdout(Stdio::null()).stderr(Stdio::null());
        control::detach(&mut command);
        command.spawn().map_err(|e| e.to_string())?;
    }
    window(computer)
}

fn begin() -> Result<(), String> {
    config::write_first()?;
    let computer = Computer::new()?;
    match std::env::args().nth(1).as_deref() {
        None => both(computer),
        Some("window") => window(computer),
        Some("tray") => icon(computer),
        Some("session") => {
            if !computer.running()
                && let Err(problem) = computer.start()
            {
                eprintln!("{problem}");
            }
            icon(computer)
        }
        Some("version") => {
            println!("slowlight-window {}", env!("CARGO_PKG_VERSION"));
            Ok(())
        }
        Some(other) => Err(format!("I do not know {other:?}. There is tray, session, window and version.")),
    }
}

fn main() -> ExitCode {
    match begin() {
        Ok(()) => ExitCode::SUCCESS,
        Err(problem) => {
            eprintln!("{problem}");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod pictures;
