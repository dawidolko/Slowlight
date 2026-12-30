/* macOS: a window at the desktop level, under the icons and on every space. */

use crate::{
    COVERED,
    cover::{Rect, share},
};
use objc2::{MainThreadMarker, rc::Retained};
use objc2_app_kit::{NSScreen, NSView, NSWindow, NSWindowCollectionBehavior};
use objc2_core_foundation::{CFDictionary, CFNumber, CFString, CGRect};
use objc2_core_graphics::{
    CGMainDisplayID, CGRectMakeWithDictionaryRepresentation, CGSessionCopyCurrentDictionary, CGWindowLevelForKey,
    CGWindowLevelKey, CGWindowListCopyWindowInfo, CGWindowListOption, kCGWindowAlpha, kCGWindowBounds, kCGWindowLayer,
    kCGWindowOwnerPID,
};
use std::ffi::c_void;
use winit::{
    dpi::{LogicalPosition, LogicalSize},
    event_loop::EventLoopBuilder,
    monitor::MonitorHandle,
    platform::macos::{ActivationPolicy, EventLoopBuilderExtMacOS, WindowAttributesExtMacOS},
    raw_window_handle::{HasWindowHandle, RawWindowHandle},
    window::{Window, WindowAttributes},
};

#[link(name = "IOKit", kind = "framework")]
unsafe extern "C" {
    fn IOPSCopyPowerSourcesInfo() -> *const c_void;
    fn IOPSGetProvidingPowerSourceType(snapshot: *const c_void) -> *const CFString;
}

#[link(name = "CoreFoundation", kind = "framework")]
unsafe extern "C" {
    fn CFRelease(object: *const c_void);
}

#[link(name = "CoreGraphics", kind = "framework")]
unsafe extern "C" {
    fn CGDisplayIsAsleep(display: u32) -> i32;
}

pub fn on_battery() -> bool {
    unsafe {
        let snapshot = IOPSCopyPowerSourcesInfo();
        if snapshot.is_null() {
            return false;
        }
        let source = IOPSGetProvidingPowerSourceType(snapshot);
        let battery = source.as_ref().is_some_and(|source| source.to_string() == "Battery Power");
        CFRelease(snapshot);
        battery
    }
}

fn value<T>(dictionary: &CFDictionary, key: &CFString) -> Option<*const T> {
    let found = unsafe { dictionary.value((&raw const *key).cast()) };
    (!found.is_null()).then_some(found.cast())
}

fn number(dictionary: &CFDictionary, key: &CFString) -> Option<f64> {
    value::<CFNumber>(dictionary, key).and_then(|number| unsafe { (*number).as_f64() })
}

pub fn locked() -> bool {
    let asleep = unsafe { CGDisplayIsAsleep(CGMainDisplayID()) } != 0;
    let session = CGSessionCopyCurrentDictionary();
    let key = CFString::from_static_str("CGSSessionScreenIsLocked");
    asleep || session.is_some_and(|session| value::<c_void>(&session, &key).is_some())
}

pub fn build(builder: &mut EventLoopBuilder<()>, desktop: bool) {
    let policy = if desktop { ActivationPolicy::Accessory } else { ActivationPolicy::Regular };
    builder.with_activation_policy(policy).with_activate_ignoring_other_apps(!desktop);
}

pub fn prepare(attributes: WindowAttributes, monitor: &MonitorHandle) -> WindowAttributes {
    let ratio = monitor.scale_factor();
    let place: LogicalPosition<f64> = monitor.position().to_logical(ratio);
    let size: LogicalSize<f64> = monitor.size().to_logical(ratio);
    attributes.with_position(place).with_inner_size(size).with_has_shadow(false)
}

fn native(window: &Window) -> Option<Retained<NSWindow>> {
    let RawWindowHandle::AppKit(handle) = window.window_handle().ok()?.as_raw() else { return None };
    let view: &NSView = unsafe { handle.ns_view.cast().as_ref() };
    view.window()
}

pub fn attach(window: &Window, _monitor: &MonitorHandle) -> Result<(), String> {
    let native = native(window).ok_or("The window has no NSWindow.")?;
    native.setLevel(CGWindowLevelForKey(CGWindowLevelKey::DesktopWindowLevelKey) as isize);
    native.setCollectionBehavior(
        NSWindowCollectionBehavior::CanJoinAllSpaces
            | NSWindowCollectionBehavior::Stationary
            | NSWindowCollectionBehavior::IgnoresCycle,
    );
    native.setIgnoresMouseEvents(true);
    native.orderFrontRegardless();
    Ok(())
}

pub fn leave() {}

#[derive(Default)]
pub struct Eyes {}

impl Eyes {
    /* The menu bar and the Dock stay visible over a maximised window, so only the area between them counts. */
    pub fn covered(&self, window: &Window, _monitor: &MonitorHandle) -> bool {
        area(window).is_some_and(|area| share(area, &windows()) >= COVERED)
    }
}

fn area(window: &Window) -> Option<Rect> {
    let main = MainThreadMarker::new()?;
    let first = NSScreen::screens(main).firstObject()?.frame();
    let free = native(window)?.screen()?.visibleFrame();
    let top = first.size.height - free.origin.y - free.size.height;
    Some(Rect::new(free.origin.x, top, free.size.width, free.size.height))
}

fn windows() -> Vec<Rect> {
    let options = CGWindowListOption::OptionOnScreenOnly | CGWindowListOption::ExcludeDesktopElements;
    let Some(list) = CGWindowListCopyWindowInfo(options, 0) else { return Vec::new() };
    let own = f64::from(std::process::id());
    (0..list.count())
        .filter_map(|i| unsafe {
            let info = &*list.value_at_index(i).cast::<CFDictionary>();
            let layer = number(info, kCGWindowLayer)?;
            let alpha = number(info, kCGWindowAlpha)?;
            let owner = number(info, kCGWindowOwnerPID)?;
            if layer != 0.0 || alpha < 0.95 || owner == own {
                return None;
            }
            let bounds = value::<CFDictionary>(info, kCGWindowBounds)?;
            let mut rect = CGRect::default();
            CGRectMakeWithDictionaryRepresentation(Some(&*bounds), &mut rect)
                .then(|| Rect::new(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height))
        })
        .collect()
}
