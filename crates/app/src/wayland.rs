/*
 * Wayland: one surface on the background layer of every output. The compositor
 * says when a surface can be seen: no frame callback, no next frame.
 */

use crate::{
    Options, config::Config, control::Running, gpu, gpu::Gpu, report, screen::Screen, system, watch::Watch,
};
use raw_window_handle::{
    DisplayHandle, HandleError, HasDisplayHandle, RawDisplayHandle, RawWindowHandle, WaylandDisplayHandle,
    WaylandWindowHandle,
};
use smithay_client_toolkit::{
    compositor::{CompositorHandler, CompositorState, FrameCallbackData, Region},
    delegate_dispatch2, delegate_registry,
    dispatch2::Dispatch2,
    output::{OutputHandler, OutputInfo, OutputState},
    reexports::{
        calloop::EventLoop,
        calloop_wayland_source::WaylandSource,
        protocols::wp::viewporter::client::{
            wp_viewport::{self, WpViewport},
            wp_viewporter::{self, WpViewporter},
        },
    },
    registry::{ProvidesRegistryState, RegistryState},
    registry_handlers,
    shell::{
        WaylandSurface,
        wlr_layer::{
            Anchor, KeyboardInteractivity, Layer, LayerShell, LayerShellHandler, LayerSurface, LayerSurfaceConfigure,
        },
    },
};
use std::{
    ptr::NonNull,
    time::{Duration, Instant},
};
use wayland_client::{
    Connection, Proxy, QueueHandle,
    globals::registry_queue_init,
    protocol::{
        wl_output::{Transform, WlOutput},
        wl_surface::WlSurface,
    },
};

const LOOK_AROUND: Duration = Duration::from_secs(1);
const UNSEEN_AFTER: Duration = Duration::from_millis(1500);
const NO_LAYER: &str = "\
This Wayland desktop has no layer shell, so no program can draw under its icons. GNOME is the known case.
Make a timed wallpaper instead, which GNOME itself changes with the hour:
  slowlight export gnome dunes";

#[derive(Debug)]
struct Link(Connection);

impl Link {
    fn raw(&self) -> RawDisplayHandle {
        let display = NonNull::new(self.0.backend().display_ptr()).expect("a live connection has a display");
        RawDisplayHandle::Wayland(WaylandDisplayHandle::new(display.cast()))
    }
}

impl HasDisplayHandle for Link {
    fn display_handle(&self) -> Result<DisplayHandle<'_>, HandleError> {
        Ok(unsafe { DisplayHandle::borrow_raw(self.raw()) })
    }
}

/* The fields go in this order: the picture has to end before the surface it is drawn on. */
struct Sheet {
    screen: Option<Screen>,
    viewport: Option<WpViewport>,
    layer: LayerSurface,
    output: WlOutput,
    name: String,
    ratio: f64,
    waiting: Option<Instant>,
}

struct Wayland {
    sheets: Vec<Sheet>,
    gpu: Option<Gpu>,
    options: Options,
    config: Config,
    watch: Watch,
    registry: RegistryState,
    outputs: OutputState,
    compositor: CompositorState,
    shell: LayerShell,
    viewporter: Option<WpViewporter>,
    link: Connection,
    problem: Option<String>,
    done: bool,
}

/* Real pixels for one unit of the layout, which the compositor may scale by a fraction such as 1.25. */
fn pixel_ratio(info: &OutputInfo) -> f64 {
    let whole = f64::from(info.scale_factor.max(1));
    let Some(mode) = info.modes.iter().find(|mode| mode.current) else { return whole };
    let turned = matches!(
        info.transform,
        Transform::_90 | Transform::_270 | Transform::Flipped90 | Transform::Flipped270
    );
    let width = if turned { mode.dimensions.1 } else { mode.dimensions.0 };
    match info.logical_size {
        Some((logical, _)) if logical > 0 && width > 0 => f64::from(width) / f64::from(logical),
        _ => whole,
    }
}

pub fn run(options: Options, config: Config) -> Result<(), String> {
    let link = Connection::connect_to_env().map_err(|e| format!("Wayland did not answer: {e}"))?;
    let (globals, queue) = registry_queue_init::<Wayland>(&link).map_err(|e| e.to_string())?;
    let handle = queue.handle();
    let shell = LayerShell::bind(&globals, &handle).map_err(|_| NO_LAYER.to_string())?;
    let mut events: EventLoop<Wayland> = EventLoop::try_new().map_err(|e| e.to_string())?;
    WaylandSource::new(link.clone(), queue).insert(events.handle()).map_err(|e| e.to_string())?;
    let mut app = Wayland {
        sheets: Vec::new(),
        gpu: None,
        watch: Watch::new(&config),
        options,
        config,
        registry: RegistryState::new(&globals),
        outputs: OutputState::new(&globals, &handle),
        compositor: CompositorState::bind(&globals, &handle).map_err(|e| e.to_string())?,
        shell,
        viewporter: globals.bind(&handle, 1..=1, Quiet).ok(),
        link,
        problem: None,
        done: false,
    };
    let end = app.options.seconds.map(|seconds| Instant::now() + Duration::from_secs_f64(seconds));
    let mut look_at = Instant::now();
    while !app.done && end.is_none_or(|end| Instant::now() < end) {
        if Instant::now() >= look_at {
            look_at = Instant::now() + LOOK_AROUND;
            app.look_around();
        }
        app.paint(&handle);
        let mut wake = end.map_or(look_at, |end| end.min(look_at));
        for sheet in app.sheets.iter().filter(|sheet| sheet.waiting.is_none()) {
            if let Some(due) = sheet.screen.as_ref().and_then(Screen::due) {
                wake = wake.min(due);
            }
        }
        let rest = wake.saturating_duration_since(Instant::now());
        events.dispatch(Some(rest), &mut app).map_err(|e| format!("The connection to Wayland ended: {e}"))?;
    }
    if let Some(gpu) = &app.gpu {
        report::write(&app.options, gpu, app.sheets.iter().filter_map(|sheet| sheet.screen.as_ref()))?;
    }
    app.sheets.clear();
    app.problem.map_or(Ok(()), Err)
}

impl Wayland {
    fn look_around(&mut self) {
        if Running::asked_to_stop() {
            self.done = true;
            return;
        }
        let Some(gpu) = &self.gpu else { return };
        let screens = self.sheets.iter_mut().filter_map(|sheet| sheet.screen.as_mut());
        self.watch.refresh(gpu, &self.options, &mut self.config, screens);
        let (battery, locked) = (system::on_battery(), system::locked());
        for sheet in &mut self.sheets {
            let Some(screen) = &mut sheet.screen else { continue };
            screen.situation.battery = battery;
            screen.situation.locked = locked;
            screen.situation.covered = sheet.waiting.is_some_and(|since| since.elapsed() > UNSEEN_AFTER);
            screen.follow(&self.config, self.options.verbose);
        }
    }

    fn paint(&mut self, handle: &QueueHandle<Self>) {
        let Some(gpu) = &self.gpu else { return };
        for sheet in self.sheets.iter_mut().filter(|sheet| sheet.waiting.is_none()) {
            let Some(screen) = &mut sheet.screen else { continue };
            if screen.due().is_none_or(|due| due > Instant::now()) {
                continue;
            }
            let surface = sheet.layer.wl_surface();
            surface.frame(handle, FrameCallbackData(surface.clone()));
            let before = screen.tally.frames;
            screen.paint(gpu, &self.config);
            if screen.tally.frames > before {
                sheet.waiting = Some(Instant::now());
            }
        }
    }

    fn lay(&mut self, handle: &QueueHandle<Self>, output: WlOutput) {
        let Some(info) = self.outputs.info(&output) else { return };
        let name = info.name.clone().unwrap_or_else(|| format!("screen-{}", self.sheets.len() + 1));
        let surface = self.compositor.create_surface(handle);
        let viewport = self.viewporter.as_ref().map(|porter| porter.get_viewport(&surface, handle, Quiet));
        let layer =
            self.shell.create_layer_surface(handle, surface, Layer::Background, Some("wallpaper"), Some(&output));
        layer.set_anchor(Anchor::all());
        layer.set_exclusive_zone(-1);
        layer.set_keyboard_interactivity(KeyboardInteractivity::None);
        if let Ok(nothing) = Region::new(&self.compositor) {
            layer.wl_surface().set_input_region(Some(nothing.wl_region()));
        }
        layer.commit();
        let ratio = pixel_ratio(&info);
        self.sheets.push(Sheet { screen: None, viewport, layer, output, name, ratio, waiting: None });
    }

    fn fit(&mut self, layer: &LayerSurface, size: (u32, u32)) -> Result<(), String> {
        let Some(sheet) = self.sheets.iter_mut().find(|sheet| sheet.layer == *layer) else { return Ok(()) };
        if size.0 == 0 || size.1 == 0 {
            return Ok(());
        }
        let surface = sheet.layer.wl_surface();
        let ratio = match &sheet.viewport {
            Some(viewport) => {
                viewport.set_destination(size.0 as i32, size.1 as i32);
                sheet.ratio
            }
            None => {
                surface.set_buffer_scale(sheet.ratio.ceil() as i32);
                sheet.ratio.ceil()
            }
        };
        let pixels = |length: u32| (f64::from(length) * ratio).round() as u32;
        let size = (pixels(size.0), pixels(size.1));
        if let (Some(screen), Some(gpu)) = (&mut sheet.screen, &self.gpu) {
            screen.resize(gpu, size, ratio);
            sheet.waiting = None;
            return Ok(());
        }
        let link = Link(self.link.clone());
        let window = NonNull::new(surface.id().as_ptr()).ok_or("The surface is gone.")?;
        let target = || wgpu::SurfaceTargetUnsafe::RawHandle {
            raw_display_handle: Some(link.raw()),
            raw_window_handle: RawWindowHandle::Wayland(WaylandWindowHandle::new(window.cast())),
        };
        if self.gpu.is_none() {
            let instance = gpu::instance(Some(Box::new(Link(self.link.clone()))));
            let first = unsafe { instance.create_surface_unsafe(target()) }.map_err(|e| e.to_string())?;
            let gpu = Gpu::new(instance, Some(&first))?;
            if self.options.verbose {
                eprintln!("Wayland on {}", gpu.describe());
            }
            self.gpu = Some(gpu);
        }
        let gpu = self.gpu.as_ref().expect("the device was just opened");
        let picture = unsafe { gpu.instance.create_surface_unsafe(target()) }.map_err(|e| e.to_string())?;
        sheet.screen = Some(Screen::new(gpu, picture, size, ratio, sheet.name.clone(), &self.config)?);
        Ok(())
    }
}

impl CompositorHandler for Wayland {
    fn scale_factor_changed(&mut self, _: &Connection, _: &QueueHandle<Self>, _: &WlSurface, _: i32) {}

    fn transform_changed(&mut self, _: &Connection, _: &QueueHandle<Self>, _: &WlSurface, _: Transform) {}

    fn frame(&mut self, _: &Connection, _: &QueueHandle<Self>, surface: &WlSurface, _: u32) {
        let Some(sheet) = self.sheets.iter_mut().find(|sheet| sheet.layer.wl_surface() == surface) else { return };
        sheet.waiting = None;
        if let Some(screen) = &mut sheet.screen
            && screen.situation.covered
        {
            screen.situation.covered = false;
            screen.follow(&self.config, self.options.verbose);
        }
    }

    fn surface_enter(&mut self, _: &Connection, _: &QueueHandle<Self>, _: &WlSurface, _: &WlOutput) {}

    fn surface_leave(&mut self, _: &Connection, _: &QueueHandle<Self>, _: &WlSurface, _: &WlOutput) {}
}

impl OutputHandler for Wayland {
    fn output_state(&mut self) -> &mut OutputState {
        &mut self.outputs
    }

    fn new_output(&mut self, _: &Connection, handle: &QueueHandle<Self>, output: WlOutput) {
        self.lay(handle, output);
    }

    fn update_output(&mut self, _: &Connection, _: &QueueHandle<Self>, output: WlOutput) {
        let Some(info) = self.outputs.info(&output) else { return };
        if let Some(sheet) = self.sheets.iter_mut().find(|sheet| sheet.output == output) {
            sheet.ratio = pixel_ratio(&info);
        }
    }

    fn output_destroyed(&mut self, _: &Connection, _: &QueueHandle<Self>, output: WlOutput) {
        self.sheets.retain(|sheet| sheet.output != output);
    }
}

impl LayerShellHandler for Wayland {
    fn closed(&mut self, _: &Connection, _: &QueueHandle<Self>, layer: &LayerSurface) {
        self.sheets.retain(|sheet| sheet.layer != *layer);
    }

    fn configure(
        &mut self,
        _: &Connection,
        _: &QueueHandle<Self>,
        layer: &LayerSurface,
        configure: LayerSurfaceConfigure,
        _: u32,
    ) {
        if let Err(problem) = self.fit(layer, configure.new_size) {
            self.problem = Some(problem);
            self.done = true;
        }
    }
}

impl ProvidesRegistryState for Wayland {
    fn registry(&mut self) -> &mut RegistryState {
        &mut self.registry
    }
    registry_handlers![OutputState];
}

/* The viewport protocol sends no events. */
struct Quiet;

impl Dispatch2<WpViewporter, Wayland> for Quiet {
    fn event(
        &self,
        _: &mut Wayland,
        _: &WpViewporter,
        _: wp_viewporter::Event,
        _: &Connection,
        _: &QueueHandle<Wayland>,
    ) {
    }
}

impl Dispatch2<WpViewport, Wayland> for Quiet {
    fn event(
        &self,
        _: &mut Wayland,
        _: &WpViewport,
        _: wp_viewport::Event,
        _: &Connection,
        _: &QueueHandle<Wayland>,
    ) {
    }
}

delegate_registry!(Wayland);
delegate_dispatch2!(Wayland);

pub fn outputs() -> Result<Vec<String>, String> {
    let link = Connection::connect_to_env().map_err(|e| e.to_string())?;
    let (globals, mut queue) = registry_queue_init::<Names>(&link).map_err(|e| e.to_string())?;
    let handle = queue.handle();
    let mut names = Names { registry: RegistryState::new(&globals), outputs: OutputState::new(&globals, &handle) };
    for _ in 0..2 {
        queue.roundtrip(&mut names).map_err(|e| e.to_string())?;
    }
    let all = names.outputs.outputs().filter_map(|output| names.outputs.info(&output));
    Ok(all
        .enumerate()
        .map(|(i, info)| {
            let (w, h) = info.modes.iter().find(|mode| mode.current).map_or((0, 0), |mode| mode.dimensions);
            format!("{}  {w}x{h}", info.name.unwrap_or_else(|| format!("screen-{}", i + 1)))
        })
        .collect())
}

struct Names {
    registry: RegistryState,
    outputs: OutputState,
}

impl OutputHandler for Names {
    fn output_state(&mut self) -> &mut OutputState {
        &mut self.outputs
    }

    fn new_output(&mut self, _: &Connection, _: &QueueHandle<Self>, _: WlOutput) {}

    fn update_output(&mut self, _: &Connection, _: &QueueHandle<Self>, _: WlOutput) {}

    fn output_destroyed(&mut self, _: &Connection, _: &QueueHandle<Self>, _: WlOutput) {}
}

impl ProvidesRegistryState for Names {
    fn registry(&mut self) -> &mut RegistryState {
        &mut self.registry
    }
    registry_handlers![OutputState];
}

delegate_registry!(Names);
delegate_dispatch2!(Names);
