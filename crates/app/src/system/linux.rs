/*
 * Linux with X11: a window of the desktop type under all others. Battery and
 * lock come from files the kernel and systemd keep. Wayland has its own module.
 */

use crate::{
    COVERED,
    cover::{Rect, share},
};
use std::fs;
use winit::{
    event_loop::EventLoopBuilder,
    monitor::MonitorHandle,
    platform::x11::{EventLoopBuilderExtX11, WindowAttributesExtX11, WindowType},
    raw_window_handle::{HasWindowHandle, RawWindowHandle},
    window::{Window, WindowAttributes},
};
use x11rb::{
    connection::Connection,
    protocol::{
        screensaver::{ConnectionExt as _, State},
        xproto::{AtomEnum, ChangeWindowAttributesAux, ConfigureWindowAux, ConnectionExt, PropMode, StackMode},
    },
    rust_connection::RustConnection,
    wrapper::ConnectionExt as _,
};

pub fn on_battery() -> bool {
    let Ok(supplies) = fs::read_dir("/sys/class/power_supply") else { return false };
    let mut battery = false;
    for supply in supplies.flatten() {
        let read = |name| fs::read_to_string(supply.path().join(name)).unwrap_or_default();
        match read("type").trim() {
            "Mains" | "USB" if read("online").trim() == "1" => return false,
            "Battery" if read("scope").trim() != "Device" && read("status").trim() == "Discharging" => battery = true,
            _ => {}
        }
    }
    battery
}

pub fn locked() -> bool {
    let Ok(session) = std::env::var("XDG_SESSION_ID") else { return false };
    fs::read_to_string(format!("/run/systemd/sessions/{session}"))
        .is_ok_and(|text| text.lines().any(|line| matches!(line, "LOCKED_HINT=1" | "LOCKED_HINT=yes")))
}

pub fn build(builder: &mut EventLoopBuilder<()>, _desktop: bool) {
    builder.with_x11();
}

pub fn prepare(attributes: WindowAttributes, monitor: &MonitorHandle) -> WindowAttributes {
    attributes
        .with_position(monitor.position())
        .with_inner_size(monitor.size())
        .with_x11_window_type(vec![WindowType::Desktop])
        .with_name("slowlight", "Slowlight")
}

fn native(window: &Window) -> Option<u32> {
    match window.window_handle().ok()?.as_raw() {
        RawWindowHandle::Xlib(handle) => Some(handle.window as u32),
        RawWindowHandle::Xcb(handle) => Some(handle.window.get()),
        _ => None,
    }
}

type Answer<T> = Result<T, Box<dyn std::error::Error>>;

fn atom(connection: &RustConnection, name: &str) -> Answer<u32> {
    Ok(connection.intern_atom(false, name.as_bytes())?.reply()?.atom)
}

fn numbers(connection: &RustConnection, window: u32, name: &str) -> Answer<Vec<u32>> {
    let property = atom(connection, name)?;
    let reply = connection.get_property(false, window, property, AtomEnum::ANY, 0, 4096)?.reply()?;
    Ok(reply.value32().map(Iterator::collect).unwrap_or_default())
}

pub fn attach(window: &Window, _monitor: &MonitorHandle) -> Result<(), String> {
    const STATES: [&str; 4] =
        ["_NET_WM_STATE_BELOW", "_NET_WM_STATE_STICKY", "_NET_WM_STATE_SKIP_TASKBAR", "_NET_WM_STATE_SKIP_PAGER"];
    let place = || -> Answer<()> {
        let own = native(window).ok_or("no X11 window")?;
        let (connection, screen) = RustConnection::connect(None)?;
        let root = connection.setup().roots[screen].root;
        let states = STATES.iter().map(|name| atom(&connection, name)).collect::<Answer<Vec<_>>>()?;
        let property = atom(&connection, "_NET_WM_STATE")?;
        connection.change_property32(PropMode::REPLACE, own, property, AtomEnum::ATOM, &states)?;
        if numbers(&connection, root, "_NET_SUPPORTING_WM_CHECK")?.is_empty() {
            connection.change_window_attributes(own, &ChangeWindowAttributesAux::new().override_redirect(1))?;
        }
        connection.sync()?;
        window.set_visible(true);
        connection.configure_window(own, &ConfigureWindowAux::new().stack_mode(StackMode::BELOW))?;
        connection.sync()?;
        Ok(())
    };
    place().map_err(|e| format!("The X server refused the desktop window: {e}"))
}

pub fn leave() {}

/* Keeps one connection open for the questions asked every second. */
pub struct Eyes {
    link: Option<(RustConnection, u32)>,
}

impl Default for Eyes {
    fn default() -> Self {
        let link = RustConnection::connect(None).ok().map(|(connection, screen)| {
            let root = connection.setup().roots[screen].root;
            (connection, root)
        });
        Self { link }
    }
}

impl Eyes {
    pub fn covered(&self, _window: &Window, monitor: &MonitorHandle) -> bool {
        self.look(monitor).unwrap_or(false)
    }

    fn look(&self, monitor: &MonitorHandle) -> Answer<bool> {
        let Some((connection, root)) = &self.link else { return Ok(false) };
        if let Ok(saver) = connection.screensaver_query_info(*root)?.reply()
            && saver.state == u8::from(State::ON)
        {
            return Ok(true);
        }
        let (place, size) = (monitor.position(), monitor.size());
        let whole = Rect::new(place.x.into(), place.y.into(), size.width.into(), size.height.into());
        let desktop = numbers(connection, *root, "_NET_CURRENT_DESKTOP")?.first().copied().unwrap_or(0);
        let area = numbers(connection, *root, "_NET_WORKAREA")?
            .as_chunks::<4>()
            .0
            .get(desktop as usize)
            .map(|&[x, y, w, h]| Rect::new(x.into(), y.into(), w.into(), h.into()).overlap(&whole))
            .filter(|area| area.area() > whole.area() * 0.6)
            .unwrap_or(whole);
        let skipped = ["_NET_WM_WINDOW_TYPE_DESKTOP", "_NET_WM_WINDOW_TYPE_DOCK"]
            .iter()
            .map(|name| atom(connection, name))
            .collect::<Answer<Vec<_>>>()?;
        let hidden = atom(connection, "_NET_WM_STATE_HIDDEN")?;
        let mut windows = Vec::new();
        for window in numbers(connection, *root, "_NET_CLIENT_LIST")? {
            let on = numbers(connection, window, "_NET_WM_DESKTOP")?.first().copied();
            let here = on.is_none_or(|on| on == desktop || on == u32::MAX);
            let types = numbers(connection, window, "_NET_WM_WINDOW_TYPE")?;
            if !here
                || types.iter().any(|kind| skipped.contains(kind))
                || numbers(connection, window, "_NET_WM_STATE")?.contains(&hidden)
            {
                continue;
            }
            let shape = connection.get_geometry(window)?.reply();
            let at = connection.translate_coordinates(window, *root, 0, 0)?.reply();
            if let (Ok(shape), Ok(at)) = (shape, at) {
                let frame = numbers(connection, window, "_NET_FRAME_EXTENTS")?;
                let [left, right, top, bottom] = frame[..].try_into().unwrap_or([0u32; 4]).map(f64::from);
                windows.push(Rect::new(
                    f64::from(at.dst_x) - left,
                    f64::from(at.dst_y) - top,
                    f64::from(shape.width) + left + right,
                    f64::from(shape.height) + top + bottom,
                ));
            }
        }
        Ok(share(area, &windows) >= COVERED)
    }
}
