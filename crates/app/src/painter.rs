/*
 * Draws one wallpaper: the baked layer now and then, the scene at reduced size,
 * and the last pass that enlarges and dithers it. The same three passes run in
 * web/player.js.
 */

use crate::{gpu::Gpu, moment::Moment};
use slowlight_scenes::{Palette, Wallpaper, clock};
use std::{
    sync::{
        Arc,
        atomic::{AtomicU8, Ordering::Relaxed},
    },
    time::{Duration, Instant},
};
use wgpu::*;

const SCENE: TextureFormat = TextureFormat::Rgb10a2Unorm;
const LAYER: TextureFormat = TextureFormat::Rgba16Float;
const FRAME_BYTES: u64 = 160;
const BAKE_EVERY: Duration = Duration::from_secs(60);
const STRIPS: u32 = 32;

pub struct Look<'a> {
    pub palette: &'a Palette,
    pub sunrise: f64,
    pub sunset: f64,
    pub ratio: f64,
    pub moment: Moment,
}

struct Baked {
    pipeline: RenderPipeline,
    front: Texture,
    back: Texture,
    strip: u32,
    fresh: Option<Instant>,
}

struct Sized {
    size: (u32, u32),
    scenes: [Texture; 2],
    baked: Option<Baked>,
}

/* Asks the graphics card how long a frame took. Without that feature the answer is None. */
struct Timer {
    queries: QuerySet,
    resolve: Buffer,
    read: Buffer,
    state: Arc<AtomicU8>,
}

const FREE: u8 = 0;
const BUSY: u8 = 1;
const DRAWN: u8 = 2;
const READY: u8 = 3;

pub struct Painter {
    module: ShaderModule,
    scene: RenderPipeline,
    finish: RenderPipeline,
    empty: Texture,
    uniforms: [Buffer; 2],
    present: Buffer,
    bakes: bool,
    sized: Option<Sized>,
    timer: Option<Timer>,
}

impl Painter {
    pub fn new(gpu: &Gpu, wallpaper: &Wallpaper, format: TextureFormat) -> Self {
        let module = gpu.device.create_shader_module(ShaderModuleDescriptor {
            label: Some(&wallpaper.id),
            source: ShaderSource::Wgsl(wallpaper.code().into()),
        });
        let last = gpu.device.create_shader_module(ShaderModuleDescriptor {
            label: Some("present"),
            source: ShaderSource::Wgsl(slowlight_scenes::PRESENT.into()),
        });
        let buffer = |size, usage| {
            gpu.device.create_buffer(&BufferDescriptor { label: None, size, usage, mapped_at_creation: false })
        };
        let uniform = |size| buffer(size, BufferUsages::UNIFORM | BufferUsages::COPY_DST);
        Self {
            scene: gpu.pipeline(&gpu.scene_layout, &module, "scene", SCENE),
            finish: gpu.pipeline(&gpu.finish_layout, &last, "finish", format),
            empty: gpu.texture((1, 1), LAYER, TextureUsages::empty()),
            uniforms: [uniform(FRAME_BYTES), uniform(FRAME_BYTES)],
            present: uniform(32),
            bakes: wallpaper.bake,
            sized: None,
            timer: gpu.timed.then(|| Timer {
                queries: gpu.device.create_query_set(&QuerySetDescriptor {
                    label: None,
                    ty: QueryType::Timestamp,
                    count: 2,
                }),
                resolve: buffer(16, BufferUsages::QUERY_RESOLVE | BufferUsages::COPY_SRC),
                read: buffer(16, BufferUsages::COPY_DST | BufferUsages::MAP_READ),
                state: Arc::new(AtomicU8::new(FREE)),
            }),
            module,
        }
    }

    fn fit(&mut self, gpu: &Gpu, size: (u32, u32)) {
        if self.sized.as_ref().is_some_and(|sized| sized.size == size) {
            return;
        }
        let texture = |format| gpu.texture(size, format, TextureUsages::empty());
        self.sized = Some(Sized {
            size,
            scenes: [texture(SCENE), texture(SCENE)],
            baked: self.bakes.then(|| Baked {
                pipeline: gpu.pipeline(&gpu.scene_layout, &self.module, "still_layer", LAYER),
                front: texture(LAYER),
                back: texture(LAYER),
                strip: 0,
                fresh: None,
            }),
        });
    }

    fn numbers(size: (u32, u32), output: (u32, u32), look: &Look, seconds: f64) -> [f32; 40] {
        let moment = look.moment;
        let sun = clock::sun(moment.hour, look.sunrise, look.sunset);
        let (w, h) = (size.0 as f32, size.1 as f32);
        let mut data = [0.0; 40];
        data[..4].copy_from_slice(&[w, h, 1.0 / w, 1.0 / h]);
        data[4..8].copy_from_slice(&[output.0 as f32, output.1 as f32, look.ratio as f32, h / output.1 as f32]);
        data[8..11].copy_from_slice(&[seconds as f32, moment.hour as f32, moment.sidereal as f32]);
        data[12..16].copy_from_slice(&[sun.x, sun.elevation, sun.day, sun.dusk]);
        for (i, tone) in look.palette.tones(&sun).iter().enumerate() {
            data[16 + i * 4..20 + i * 4].copy_from_slice(&[tone[0], tone[1], tone[2], 1.0]);
        }
        data
    }

    fn scene_group(gpu: &Gpu, uniform: &Buffer, layer: &Texture) -> BindGroup {
        gpu.device.create_bind_group(&BindGroupDescriptor {
            label: None,
            layout: &gpu.scene_layout,
            entries: &[
                BindGroupEntry { binding: 0, resource: uniform.as_entire_binding() },
                BindGroupEntry {
                    binding: 1,
                    resource: BindingResource::TextureView(&layer.create_view(&Default::default())),
                },
                BindGroupEntry { binding: 2, resource: BindingResource::Sampler(&gpu.sampler) },
            ],
        })
    }

    /*
     * `scale` is the size of the scene against the output. A new baked layer is
     * drawn at once the first time and then in strips over many frames.
     */
    pub fn draw(
        &mut self,
        gpu: &Gpu,
        target: &TextureView,
        output: (u32, u32),
        scale: f64,
        look: &Look,
        whole_bake: bool,
    ) {
        let moment = look.moment;
        let side = |length: u32| ((f64::from(length) * scale).round() as u32).max(8);
        let size = (side(output.0), side(output.1));
        self.fit(gpu, size);
        let sized = self.sized.as_mut().expect("textures were just made");

        let blend = clock::wrap_blend(moment.seconds);
        let frames = if blend > 0.0 { 2 } else { 1 };
        for (i, buffer) in self.uniforms.iter().take(frames).enumerate() {
            let seconds = moment.seconds - clock::PERIOD * i as f64;
            let numbers = Self::numbers(size, output, look, seconds);
            gpu.queue.write_buffer(buffer, 0, bytemuck::cast_slice(&numbers));
        }
        let (w, h) = (size.0 as f32, size.1 as f32);
        let enlarge = if size.1 < output.1 { 1.0 } else { 0.0 };
        let present = [w, h, 1.0 / w, 1.0 / h, blend as f32, enlarge, 0.0, 0.0];
        gpu.queue.write_buffer(&self.present, 0, bytemuck::cast_slice(&present));

        let mut encoder = gpu.device.create_command_encoder(&Default::default());
        let timer = self.timer.as_ref().filter(|timer| timer.state.load(Relaxed) == FREE);
        let mut start = timer.map(|timer| RenderPassTimestampWrites {
            query_set: &timer.queries,
            beginning_of_pass_write_index: Some(0),
            end_of_pass_write_index: None,
        });
        let group = Self::scene_group(gpu, &self.uniforms[0], &self.empty);
        if let Some(baked) = &mut sized.baked {
            let first = baked.fresh.is_none() || whole_bake;
            let old = baked.fresh.is_none_or(|time| time.elapsed() >= BAKE_EVERY);
            if first || old || baked.strip > 0 {
                let rows = size.1.div_ceil(STRIPS);
                let (top, height) = if first { (0, size.1) } else { (baked.strip * rows, rows) };
                if top < size.1 {
                    let view = baked.back.create_view(&Default::default());
                    let mut pass = begin(&mut encoder, &view, top == 0, start.take());
                    pass.set_pipeline(&baked.pipeline);
                    pass.set_bind_group(0, &group, &[]);
                    pass.set_scissor_rect(0, top, size.0, height.min(size.1 - top));
                    pass.draw(0..3, 0..1);
                }
                baked.strip += 1;
                if first || baked.strip * rows >= size.1 {
                    std::mem::swap(&mut baked.front, &mut baked.back);
                    baked.strip = 0;
                    baked.fresh = Some(Instant::now());
                }
            }
        }

        let layer = sized.baked.as_ref().map_or(&self.empty, |baked| &baked.front);
        for i in 0..frames {
            let view = sized.scenes[i].create_view(&Default::default());
            let group = Self::scene_group(gpu, &self.uniforms[i], layer);
            let mut pass = begin(&mut encoder, &view, true, start.take());
            pass.set_pipeline(&self.scene);
            pass.set_bind_group(0, &group, &[]);
            pass.draw(0..3, 0..1);
        }

        let views = sized.scenes.each_ref().map(|scene| scene.create_view(&Default::default()));
        let group = gpu.device.create_bind_group(&BindGroupDescriptor {
            label: None,
            layout: &gpu.finish_layout,
            entries: &[
                BindGroupEntry { binding: 0, resource: self.present.as_entire_binding() },
                BindGroupEntry { binding: 1, resource: BindingResource::TextureView(&views[0]) },
                BindGroupEntry { binding: 2, resource: BindingResource::TextureView(&views[1]) },
                BindGroupEntry { binding: 3, resource: BindingResource::Sampler(&gpu.sampler) },
            ],
        });
        {
            let stamp = timer.map(|timer| RenderPassTimestampWrites {
                query_set: &timer.queries,
                beginning_of_pass_write_index: None,
                end_of_pass_write_index: Some(1),
            });
            let mut pass = begin(&mut encoder, target, true, stamp);
            pass.set_pipeline(&self.finish);
            pass.set_bind_group(0, &group, &[]);
            pass.draw(0..3, 0..1);
        }
        gpu.queue.submit([encoder.finish()]);
        if let Some(timer) = timer {
            timer.state.store(BUSY, Relaxed);
            let state = timer.state.clone();
            gpu.queue.on_submitted_work_done(move || state.store(DRAWN, Relaxed));
        }
    }

    /*
     * Metal does not wait for a pass before it copies the times of that pass, so
     * the copy is a submission of its own, made once the card says the frame is done.
     */
    fn collect(timer: &Timer, gpu: &Gpu) {
        let mut encoder = gpu.device.create_command_encoder(&Default::default());
        encoder.resolve_query_set(&timer.queries, 0..2, &timer.resolve, 0);
        encoder.copy_buffer_to_buffer(&timer.resolve, 0, &timer.read, 0, 16);
        gpu.queue.submit([encoder.finish()]);
        timer.state.store(BUSY, Relaxed);
        let state = timer.state.clone();
        timer.read.map_async(MapMode::Read, .., move |answer| {
            state.store(if answer.is_ok() { READY } else { FREE }, Relaxed);
        });
    }

    /* Milliseconds of graphics time of an earlier frame, once for each frame that was timed. */
    pub fn measured(&self, gpu: &Gpu) -> Option<f64> {
        let _ = gpu.device.poll(PollType::Poll);
        let timer = self.timer.as_ref()?;
        if timer.state.load(Relaxed) == DRAWN {
            Self::collect(timer, gpu);
        }
        if timer.state.load(Relaxed) != READY {
            return None;
        }
        let ticks = {
            let view = timer.read.get_mapped_range(..).ok()?;
            let bytes: [u8; 16] = view[..16].try_into().ok()?;
            bytemuck::cast::<_, [u64; 2]>(bytes)
        };
        timer.read.unmap();
        timer.state.store(FREE, Relaxed);
        let spent = ticks[1].checked_sub(ticks[0])? as f64 * f64::from(gpu.queue.get_timestamp_period()) / 1e6;
        (spent > 0.0 && spent < 2000.0).then_some(spent)
    }
}

fn begin<'a>(
    encoder: &'a mut CommandEncoder,
    view: &'a TextureView,
    clear: bool,
    timestamp_writes: Option<RenderPassTimestampWrites<'a>>,
) -> RenderPass<'a> {
    encoder.begin_render_pass(&RenderPassDescriptor {
        label: None,
        color_attachments: &[Some(RenderPassColorAttachment {
            view,
            depth_slice: None,
            resolve_target: None,
            ops: Operations {
                load: if clear { LoadOp::Clear(Color::BLACK) } else { LoadOp::Load },
                store: StoreOp::Store,
            },
        })],
        depth_stencil_attachment: None,
        timestamp_writes,
        occlusion_query_set: None,
        multiview_mask: None,
    })
}
