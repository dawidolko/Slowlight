/* One graphics device for all screens, and the layouts every wallpaper shares. */

use wgpu::*;

pub struct Gpu {
    pub instance: Instance,
    pub adapter: Adapter,
    pub device: Device,
    pub queue: Queue,
    pub timed: bool,
    pub scene_layout: BindGroupLayout,
    pub finish_layout: BindGroupLayout,
    pub sampler: Sampler,
}

pub fn instance(display: Option<Box<dyn wgpu::wgt::WgpuHasDisplayHandle>>) -> Instance {
    let mut description = InstanceDescriptor::new_without_display_handle();
    description.backends = Backends::from_env().unwrap_or(Backends::PRIMARY | Backends::GL);
    description.display = display;
    Instance::new(description)
}

fn texture_entry(binding: u32) -> BindGroupLayoutEntry {
    BindGroupLayoutEntry {
        binding,
        visibility: ShaderStages::FRAGMENT,
        ty: BindingType::Texture {
            sample_type: TextureSampleType::Float { filterable: true },
            view_dimension: TextureViewDimension::D2,
            multisampled: false,
        },
        count: None,
    }
}

fn uniform_entry() -> BindGroupLayoutEntry {
    BindGroupLayoutEntry {
        binding: 0,
        visibility: ShaderStages::VERTEX_FRAGMENT,
        ty: BindingType::Buffer { ty: BufferBindingType::Uniform, has_dynamic_offset: false, min_binding_size: None },
        count: None,
    }
}

fn sampler_entry(binding: u32) -> BindGroupLayoutEntry {
    BindGroupLayoutEntry {
        binding,
        visibility: ShaderStages::FRAGMENT,
        ty: BindingType::Sampler(SamplerBindingType::Filtering),
        count: None,
    }
}

impl Gpu {
    /* Prefers the graphics chip that uses less power; takes the software one when there is no other. */
    pub fn new(instance: Instance, surface: Option<&Surface<'_>>) -> Result<Self, String> {
        let ask = |force_fallback_adapter| {
            pollster::block_on(instance.request_adapter(&RequestAdapterOptions {
                power_preference: PowerPreference::LowPower,
                force_fallback_adapter,
                compatible_surface: surface,
                ..Default::default()
            }))
        };
        let adapter = ask(false).or_else(|_| ask(true)).map_err(|e| format!("No usable graphics adapter: {e}"))?;
        let timed = adapter.features().contains(Features::TIMESTAMP_QUERY);
        let (device, queue) = pollster::block_on(adapter.request_device(&DeviceDescriptor {
            label: Some("slowlight"),
            required_features: if timed { Features::TIMESTAMP_QUERY } else { Features::empty() },
            required_limits: Limits::downlevel_webgl2_defaults().using_resolution(adapter.limits()),
            memory_hints: MemoryHints::MemoryUsage,
            ..Default::default()
        }))
        .map_err(|e| format!("The graphics device did not open: {e}"))?;
        let scene_layout = device.create_bind_group_layout(&BindGroupLayoutDescriptor {
            label: Some("scene"),
            entries: &[uniform_entry(), texture_entry(1), sampler_entry(2)],
        });
        let finish_layout = device.create_bind_group_layout(&BindGroupLayoutDescriptor {
            label: Some("finish"),
            entries: &[uniform_entry(), texture_entry(1), texture_entry(2), sampler_entry(3)],
        });
        let sampler = device.create_sampler(&SamplerDescriptor {
            mag_filter: FilterMode::Linear,
            min_filter: FilterMode::Linear,
            ..Default::default()
        });
        Ok(Self { instance, adapter, device, queue, timed, scene_layout, finish_layout, sampler })
    }

    pub fn describe(&self) -> String {
        let info = self.adapter.get_info();
        format!("{} ({:?}, {:?})", info.name, info.backend, info.device_type)
    }

    pub fn pipeline(
        &self,
        layout: &BindGroupLayout,
        module: &ShaderModule,
        entry: &str,
        format: TextureFormat,
    ) -> RenderPipeline {
        let layout = self.device.create_pipeline_layout(&PipelineLayoutDescriptor {
            label: None,
            bind_group_layouts: &[Some(layout)],
            immediate_size: 0,
        });
        self.device.create_render_pipeline(&RenderPipelineDescriptor {
            label: Some(entry),
            layout: Some(&layout),
            vertex: VertexState {
                module,
                entry_point: Some("screen"),
                compilation_options: Default::default(),
                buffers: &[],
            },
            primitive: PrimitiveState::default(),
            depth_stencil: None,
            multisample: MultisampleState::default(),
            fragment: Some(FragmentState {
                module,
                entry_point: Some(entry),
                compilation_options: Default::default(),
                targets: &[Some(format.into())],
            }),
            multiview_mask: None,
            cache: None,
        })
    }

    pub fn texture(&self, size: (u32, u32), format: TextureFormat, more: TextureUsages) -> Texture {
        self.device.create_texture(&TextureDescriptor {
            label: None,
            size: Extent3d { width: size.0, height: size.1, depth_or_array_layers: 1 },
            mip_level_count: 1,
            sample_count: 1,
            dimension: TextureDimension::D2,
            format,
            usage: TextureUsages::RENDER_ATTACHMENT | TextureUsages::TEXTURE_BINDING | more,
            view_formats: &[],
            texture_binding_view_dimension: None,
        })
    }
}
