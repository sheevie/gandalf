use std::sync::Arc;

use wgpu::{
    Buffer, DepthBiasState, DepthStencilState, InstanceDescriptor, RenderPassColorAttachment,
    RenderPassDescriptor, RenderPipeline, StencilState, VertexAttribute, VertexBufferLayout,
    util::{BufferInitDescriptor, DeviceExt},
    wgt::{CommandEncoderDescriptor, SamplerDescriptor, TextureViewDescriptor},
};
use winit::{event_loop::ActiveEventLoop, window::Window};

pub struct State {
    surface: wgpu::Surface<'static>,
    device: wgpu::Device,
    queue: wgpu::Queue,
    render_pipeline: RenderPipeline,

    // FIXME move these somewhere else?
    buffer: Buffer,
    index_buffer: Buffer,

    uniform_buffer: Buffer,
    uniform_bind_group: wgpu::BindGroup,
    start_time: std::time::Instant,
    window: Arc<Window>,

    texture: wgpu::Texture,
    texture_view: wgpu::TextureView,
    texture_sampler: wgpu::Sampler,
}

impl State {
    pub fn new(event_loop: &ActiveEventLoop) -> anyhow::Result<State> {
        let window = Arc::new(
            event_loop
                .create_window(Window::default_attributes())
                .unwrap(),
        );
        let instance = wgpu::Instance::new(InstanceDescriptor::new_with_display_handle(Box::new(
            event_loop.owned_display_handle(),
        )));
        let surface = instance.create_surface(window.clone())?;
        let adapter = pollster::block_on(
            instance.request_adapter(&wgpu::RequestAdapterOptionsBase::default()),
        )?;
        let (device, queue) =
            pollster::block_on(adapter.request_device(&wgpu::wgt::DeviceDescriptor::default()))?;

        let window_size = window.inner_size();
        let config = surface
            .get_default_config(&adapter, window_size.width, window_size.height)
            .unwrap();

        surface.configure(&device, &config);
        let shader = device.create_shader_module(wgpu::include_wgsl!("shader.wgsl"));
        let targets = &[Some(wgpu::ColorTargetState {
            format: config.format, // needs to match your surface
            blend: Some(wgpu::BlendState::REPLACE),
            write_mask: wgpu::ColorWrites::ALL,
        })];

        enum Color {
            R,
            G,
            B,
        }
        fn with_color(vec: [f32; 3], color: Color) -> [f32; 6] {
            let r = match color {
                Color::R => [1.0, 0.0, 0.0],
                Color::B => [0.0, 1.0, 0.0],
                Color::G => [0.0, 0.0, 1.0],
            };
            [vec[0], vec[1], vec[2], r[0], r[1], r[2]]
        }

        let r = 0.5;

        let face_vertices = [
            // xy
            with_color([r, r, r], Color::R),
            with_color([r, -r, r], Color::R),
            with_color([-r, -r, r], Color::R),
            with_color([-r, -r, r], Color::R),
            with_color([-r, r, r], Color::R),
            with_color([r, r, r], Color::R),
            // -xy
            with_color([r, r, -r], Color::R),
            with_color([r, -r, -r], Color::R),
            with_color([-r, -r, -r], Color::R),
            with_color([-r, -r, -r], Color::R),
            with_color([-r, r, -r], Color::R),
            with_color([r, r, -r], Color::R),
            // xz
            with_color([r, r, r], Color::B),
            with_color([r, r, -r], Color::B),
            with_color([-r, r, -r], Color::B),
            with_color([-r, r, -r], Color::B),
            with_color([-r, r, r], Color::B),
            with_color([r, r, r], Color::B),
            // -xz
            with_color([r, -r, r], Color::B),
            with_color([r, -r, -r], Color::B),
            with_color([-r, -r, -r], Color::B),
            with_color([-r, -r, -r], Color::B),
            with_color([-r, -r, r], Color::B),
            with_color([r, -r, r], Color::B),
            // yz
            with_color([r, r, r], Color::G),
            with_color([r, r, -r], Color::G),
            with_color([r, -r, -r], Color::G),
            with_color([r, -r, -r], Color::G),
            with_color([r, -r, r], Color::G),
            with_color([r, r, r], Color::G),
            // -xz
            with_color([-r, r, r], Color::G),
            with_color([-r, r, -r], Color::G),
            with_color([-r, -r, -r], Color::G),
            with_color([-r, -r, -r], Color::G),
            with_color([-r, -r, r], Color::G),
            with_color([-r, r, r], Color::G),
        ];
        let vertex: [[f32; 3]; 8] = [
            [r, r, r],    // 0
            [r, -r, r],   // 1
            [-r, -r, r],  // 2
            [-r, r, r],   // 3
            [r, r, -r],   // 4
            [r, -r, -r],  // 5
            [-r, -r, -r], // 6
            [-r, r, -r],  // 7
        ];

        let index_bytes = bytemuck::cast_slice::<u16, u8>(&[
            0, 1, 2, 2, 3, 0, // xy
            4, 5, 6, 6, 7, 4, // -xy
            0, 4, 7, 7, 3, 0, // xz
            1, 5, 6, 6, 2, 1, // -xz
            0, 4, 5, 5, 1, 0, // yz
            3, 7, 6, 6, 2, 3, // -yz
        ]);
        let bytes = bytemuck::cast_slice::<[f32; 6], u8>(&face_vertices);

        let buffer = device.create_buffer_init(&BufferInitDescriptor {
            label: Some("vertices"),
            contents: bytes,
            usage: wgpu::BufferUsages::VERTEX,
        });
        let index_buffer = device.create_buffer_init(&BufferInitDescriptor {
            label: Some("indices"),
            contents: index_bytes,
            usage: wgpu::BufferUsages::INDEX,
        });
        let uniform_buffer = device.create_buffer_init(&BufferInitDescriptor {
            label: Some("uniform"),
            contents: bytemuck::cast_slice(&[0.0_f32]),
            usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST,
        });

        let uniform_layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("rotation layout"),
            entries: &[wgpu::BindGroupLayoutEntry {
                binding: 0,
                visibility: wgpu::ShaderStages::VERTEX,
                ty: wgpu::BindingType::Buffer {
                    ty: wgpu::BufferBindingType::Uniform,
                    has_dynamic_offset: false,
                    min_binding_size: None,
                },
                count: None,
            }],
        });

        let uniform_bind_group = device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: Some("bind group"),
            layout: &uniform_layout,
            entries: &[wgpu::BindGroupEntry {
                binding: 0,
                resource: uniform_buffer.as_entire_binding(),
            }],
        });

        // depth buffer texture
        let sz = wgpu::Extent3d {
            width: config.width.max(1),
            height: config.height.max(1),
            depth_or_array_layers: 1,
        };

        let texture_desc = wgpu::TextureDescriptor {
            label: Some("texture"),
            size: sz,
            mip_level_count: 1,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            format: wgpu::TextureFormat::Depth32Float,
            usage: wgpu::TextureUsages::RENDER_ATTACHMENT,
            view_formats: &[],
        };
        let texture = device.create_texture(&texture_desc);
        let texture_view = texture.create_view(&TextureViewDescriptor::default());
        let texture_sampler = device.create_sampler(&SamplerDescriptor {
            label: Some("texture sampler"),
            address_mode_u: wgpu::AddressMode::ClampToEdge,
            address_mode_v: wgpu::AddressMode::ClampToEdge,
            address_mode_w: wgpu::AddressMode::ClampToEdge,
            mag_filter: wgpu::FilterMode::Linear,
            min_filter: wgpu::FilterMode::Linear,
            mipmap_filter: wgpu::MipmapFilterMode::Nearest,
            lod_min_clamp: 0.0,
            lod_max_clamp: 100.0,
            compare: Some(wgpu::CompareFunction::LessEqual),
            ..Default::default()
        });

        let render_pipeline_layout =
            device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
                label: Some("render pipeline layout"),
                bind_group_layouts: &[Some(&uniform_layout)],
                ..Default::default()
            });

        let render_pipeline = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some("pipeline"),
            layout: Some(&render_pipeline_layout),
            depth_stencil: Some(wgpu::DepthStencilState {
                format: wgpu::TextureFormat::Depth32Float,
                depth_write_enabled: Some(true),
                depth_compare: Some(wgpu::CompareFunction::Less),
                stencil: StencilState::default(),
                bias: DepthBiasState::default(),
            }),
            vertex: wgpu::VertexState {
                module: &shader,
                entry_point: Some("vs_main"),
                buffers: &[Some(VertexBufferLayout {
                    array_stride: 24,
                    step_mode: wgpu::VertexStepMode::Vertex,
                    attributes: &[
                        VertexAttribute {
                            format: wgpu::VertexFormat::Float32x3,
                            offset: 0,
                            shader_location: 0,
                        },
                        VertexAttribute {
                            format: wgpu::VertexFormat::Float32x3,
                            offset: 12,
                            shader_location: 1,
                        },
                    ],
                })],
                compilation_options: Default::default(),
            },
            fragment: Some(wgpu::FragmentState {
                module: &shader,
                entry_point: Some("fs_main"),
                targets,
                compilation_options: Default::default(),
            }),
            primitive: wgpu::PrimitiveState::default(), // triangles
            // depth_stencil: None,
            multisample: wgpu::MultisampleState::default(),
            multiview_mask: None,
            cache: None,
        });
        Ok(State {
            surface,
            queue,
            device,
            render_pipeline,
            buffer,
            index_buffer,

            uniform_buffer,
            uniform_bind_group,
            start_time: std::time::Instant::now(),
            window,

            texture,
            texture_view,
            texture_sampler,
        })
    }
    pub fn redraw(&self) {
        let texture = match self.surface.get_current_texture() {
            wgpu::CurrentSurfaceTexture::Success(texture) => texture,
            wgpu::CurrentSurfaceTexture::Suboptimal(texture) => texture,
            _ => return,
        };

        let view = texture
            .texture
            .create_view(&TextureViewDescriptor::default());
        let mut encoder = self
            .device
            .create_command_encoder(&CommandEncoderDescriptor::default());

        {
            let attatchment = Some(RenderPassColorAttachment {
                view: &view,
                resolve_target: None,
                ops: wgpu::Operations {
                    load: (wgpu::LoadOp::Clear(wgpu::Color {
                        r: 0.2,
                        g: 0.3,
                        b: 0.2,
                        a: 1.0,
                    })),
                    store: (wgpu::StoreOp::Store),
                },
                depth_slice: None,
            });
            let mut pass = encoder.begin_render_pass(&RenderPassDescriptor {
                color_attachments: &[attatchment],
                depth_stencil_attachment: Some(wgpu::RenderPassDepthStencilAttachment {
                    view: &self.texture_view,
                    depth_ops: Some(wgpu::Operations {
                        load: wgpu::LoadOp::Clear(1.0),
                        store: wgpu::StoreOp::Store,
                    }),
                    stencil_ops: None,
                }),
                ..Default::default()
            });

            let theta = self.start_time.elapsed().as_secs_f32() * 2.0;

            self.queue
                .write_buffer(&self.uniform_buffer, 0, bytemuck::cast_slice(&[theta]));

            pass.set_pipeline(&self.render_pipeline);
            pass.set_vertex_buffer(0, self.buffer.slice(..));
            pass.set_index_buffer(self.index_buffer.slice(..), wgpu::IndexFormat::Uint16);
            pass.set_bind_group(0, &self.uniform_bind_group, &[]);
            pass.draw(0..36, 0..1);
            // pass.draw_indexed(0..36, 0, 0..1);
        }

        self.queue.submit([encoder.finish()]);
        self.queue.present(texture);
        self.window.request_redraw();
    }
}
