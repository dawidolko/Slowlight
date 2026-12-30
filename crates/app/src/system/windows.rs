/*
 * Windows: the wallpaper becomes a child of the window that Explorer keeps for
 * the desktop picture. Since Windows 11 24H2 that is Progman itself, with the
 * icons above; before, it is a WorkerW behind them.
 */

use crate::{
    COVERED,
    cover::{Rect, share},
};
use std::{mem::size_of, ptr::null_mut};
use windows_sys::{
    Win32::{
        Foundation::{HWND, LPARAM, POINT, RECT},
        Graphics::{
            Dwm::{DWMWA_CLOAKED, DWMWA_EXTENDED_FRAME_BOUNDS, DwmGetWindowAttribute},
            Gdi::{
                GetMonitorInfoW, HMONITOR, MONITORINFO, MapWindowPoints, RDW_ALLCHILDREN, RDW_ERASE, RDW_INVALIDATE,
                RedrawWindow,
            },
        },
        System::{
            Power::{GetSystemPowerStatus, SYSTEM_POWER_STATUS},
            StationsAndDesktops::{CloseDesktop, OpenInputDesktop},
        },
        UI::WindowsAndMessaging::*,
    },
    core::{BOOL, w},
};
use winit::{
    event_loop::EventLoopBuilder,
    monitor::MonitorHandle,
    platform::windows::{MonitorHandleExtWindows, WindowAttributesExtWindows},
    raw_window_handle::{HasWindowHandle, RawWindowHandle},
    window::{Window, WindowAttributes},
};

const MAKE_WORKER: u32 = 0x052C;

pub fn on_battery() -> bool {
    let mut status: SYSTEM_POWER_STATUS = unsafe { std::mem::zeroed() };
    unsafe { GetSystemPowerStatus(&mut status) != 0 && status.ACLineStatus == 0 }
}

/* On the lock screen the input desktop belongs to the system and cannot be opened. */
pub fn locked() -> bool {
    const READ_OBJECTS: u32 = 1;
    unsafe {
        let desktop = OpenInputDesktop(0, 0, READ_OBJECTS);
        if desktop.is_null() {
            return true;
        }
        CloseDesktop(desktop);
        false
    }
}

pub fn build(_builder: &mut EventLoopBuilder<()>, _desktop: bool) {}

pub fn prepare(attributes: WindowAttributes, monitor: &MonitorHandle) -> WindowAttributes {
    attributes
        .with_position(monitor.position())
        .with_inner_size(monitor.size())
        .with_skip_taskbar(true)
        .with_undecorated_shadow(false)
}

fn native(window: &Window) -> Option<HWND> {
    match window.window_handle().ok()?.as_raw() {
        RawWindowHandle::Win32(handle) => Some(handle.hwnd.get() as HWND),
        _ => None,
    }
}

unsafe extern "system" fn find_worker(window: HWND, found: LPARAM) -> BOOL {
    unsafe {
        if !FindWindowExW(window, null_mut(), w!("SHELLDLL_DefView"), null_mut()).is_null() {
            *(found as *mut HWND) = FindWindowExW(null_mut(), window, w!("WorkerW"), null_mut());
        }
    }
    1
}

pub fn attach(window: &Window, monitor: &MonitorHandle) -> Result<(), String> {
    let own = native(window).ok_or("The window has no handle.")?;
    let size = monitor.size();
    let mut corner = POINT { x: monitor.position().x, y: monitor.position().y };
    unsafe {
        let program_manager = FindWindowW(w!("Progman"), null_mut());
        if program_manager.is_null() {
            return Err("Explorer is not running, so there is no desktop to draw on.".into());
        }
        let mut answer = 0;
        SendMessageTimeoutW(program_manager, MAKE_WORKER, 0xD, 1, SMTO_NORMAL, 1000, &mut answer);
        let icons = FindWindowExW(program_manager, null_mut(), w!("SHELLDLL_DefView"), null_mut());
        let raised = GetWindowLongPtrW(program_manager, GWL_EXSTYLE) as u32 & WS_EX_NOREDIRECTIONBITMAP != 0;

        let style = (GetWindowLongPtrW(own, GWL_STYLE) as u32 & !(WS_POPUP | WS_OVERLAPPEDWINDOW)) | WS_CHILD;
        SetWindowLongPtrW(own, GWL_STYLE, style as isize);
        let mut parent = program_manager;
        let mut above = null_mut();
        if raised && !icons.is_null() {
            let extended = GetWindowLongPtrW(own, GWL_EXSTYLE) as u32 | WS_EX_LAYERED;
            SetWindowLongPtrW(own, GWL_EXSTYLE, extended as isize);
            SetLayeredWindowAttributes(own, 0, 255, LWA_ALPHA);
            above = icons;
        } else {
            let mut worker: HWND = null_mut();
            EnumWindows(Some(find_worker), &raw mut worker as LPARAM);
            if !worker.is_null() {
                parent = worker;
            }
        }
        if SetParent(own, parent).is_null() {
            return Err("Explorer did not accept the wallpaper window.".into());
        }
        MapWindowPoints(null_mut(), parent, &mut corner, 1);
        let flags = SWP_NOACTIVATE | SWP_SHOWWINDOW | SWP_FRAMECHANGED;
        SetWindowPos(own, above, corner.x, corner.y, size.width as i32, size.height as i32, flags);
        if raised {
            let worker = FindWindowExW(program_manager, null_mut(), w!("WorkerW"), null_mut());
            if !worker.is_null() {
                SetWindowPos(worker, own, 0, 0, 0, 0, SWP_NOACTIVATE | SWP_NOMOVE | SWP_NOSIZE);
            }
        }
    }
    Ok(())
}

/* Lets Explorer paint its own picture again over the place the wallpaper has left. */
pub fn leave() {
    unsafe {
        let program_manager = FindWindowW(w!("Progman"), null_mut());
        RedrawWindow(program_manager, null_mut(), null_mut(), RDW_INVALIDATE | RDW_ERASE | RDW_ALLCHILDREN);
    }
}

#[derive(Default)]
pub struct Eyes;

impl Eyes {
    pub fn covered(&self, _window: &Window, monitor: &MonitorHandle) -> bool {
        let mut info: MONITORINFO = unsafe { std::mem::zeroed() };
        info.cbSize = size_of::<MONITORINFO>() as u32;
        if unsafe { GetMonitorInfoW(monitor.hmonitor() as HMONITOR, &mut info) } == 0 {
            return false;
        }
        let mut windows: Vec<Rect> = Vec::new();
        unsafe { EnumWindows(Some(collect), &raw mut windows as LPARAM) };
        share(rect(&info.rcWork), &windows) >= COVERED
    }
}

fn rect(r: &RECT) -> Rect {
    Rect { left: r.left.into(), top: r.top.into(), right: r.right.into(), bottom: r.bottom.into() }
}

unsafe extern "system" fn collect(window: HWND, list: LPARAM) -> BOOL {
    const SHELL: [&str; 4] = ["Progman", "WorkerW", "Shell_TrayWnd", "Shell_SecondaryTrayWnd"];
    unsafe {
        let mut cloaked = 0u32;
        DwmGetWindowAttribute(window, DWMWA_CLOAKED as u32, (&raw mut cloaked).cast(), 4);
        let extended = GetWindowLongPtrW(window, GWL_EXSTYLE) as u32;
        let see_through = extended & (WS_EX_TRANSPARENT | WS_EX_LAYERED) == (WS_EX_TRANSPARENT | WS_EX_LAYERED);
        if IsWindowVisible(window) == 0 || IsIconic(window) != 0 || cloaked != 0 || see_through {
            return 1;
        }
        let mut name = [0u16; 64];
        let length = GetClassNameW(window, name.as_mut_ptr(), 64).max(0) as usize;
        if SHELL.contains(&String::from_utf16_lossy(&name[..length]).as_str()) {
            return 1;
        }
        let mut bounds: RECT = std::mem::zeroed();
        let code = DwmGetWindowAttribute(
            window,
            DWMWA_EXTENDED_FRAME_BOUNDS as u32,
            (&raw mut bounds).cast(),
            size_of::<RECT>() as u32,
        );
        if code == 0 {
            (*(list as *mut Vec<Rect>)).push(rect(&bounds));
        }
    }
    1
}
