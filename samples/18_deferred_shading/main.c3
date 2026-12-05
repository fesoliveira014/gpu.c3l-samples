module deferred_shading;

import deferred_shading::abi;
import deferred_shading::geometry;
import deferred_shading::resolve;
import gpu;
import gpu::util;
import sample_args;
import sample_camera;
import sample_capture;
import sample_frame_upload;
import sample_window;
import std::io;
import std::math;


const uint CUBE_VERTEX_COUNT = 36;
const uint INSTANCE_COUNT = 9;
const usz UPLOAD_BYTES_PER_SLOT =
    abi::LIGHT_COUNT * Light::size + GeometryRoot::size + ResolveRoot::size;

struct CubeFace {
    float[<3>] normal;
    float[<3>] u_axis;
    float[<3>] v_axis;
}

const CubeFace[6] CUBE_FACES = {
    { { 0, 0, 1 },  { 1, 0, 0 },  { 0, 1, 0 } },
    { { 0, 0, -1 }, { -1, 0, 0 }, { 0, 1, 0 } },
    { { 1, 0, 0 },  { 0, 0, -1 }, { 0, 1, 0 } },
    { { -1, 0, 0 }, { 0, 0, 1 },  { 0, 1, 0 } },
    { { 0, 1, 0 },  { 1, 0, 0 },  { 0, 0, -1 } },
    { { 0, -1, 0 }, { 1, 0, 0 },  { 0, 0, 1 } },
};

<* Two vec4s per vertex: unit-cube position, face normal. *>
fn void write_cube_vertices(float* out) {
    float[<2>][6] corners = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 0 }, { 1, 1 }, { 0, 1 } };
    usz cursor = 0;
    foreach (&face : CUBE_FACES) {
        for (uint i = 0; i < 6; i++) {
            float cu = corners[i][0] * 2.0f - 1.0f;
            float cv = corners[i][1] * 2.0f - 1.0f;
            float[<3>] pos = face.normal + face.u_axis * cu + face.v_axis * cv;
            out[cursor++] = pos[0];
            out[cursor++] = pos[1];
            out[cursor++] = pos[2];
            out[cursor++] = 0.0f;
            out[cursor++] = face.normal[0];
            out[cursor++] = face.normal[1];
            out[cursor++] = face.normal[2];
            out[cursor++] = 0.0f;
        }
    }
}

fn void write_instances(float* out) {
    float[<3>][INSTANCE_COUNT] centers = {
        { 0.0, -0.15, 0.0 },
        { -3.0, 1.0, -2.5 }, { 0.0, 1.6, 0.0 }, { 3.2, 0.8, -1.0 },
        { -1.5, 0.6, 2.8 },  { 2.0, 0.9, 2.2 }, { -3.5, 0.9, 1.5 },
        { 1.0, 0.5, -3.4 },  { 4.0, 1.4, 3.0 },
    };
    float[<3>][INSTANCE_COUNT] scales = {
        { 9.0, 0.15, 9.0 },
        { 0.9, 1.0, 0.9 }, { 0.8, 1.6, 0.8 }, { 1.1, 0.8, 1.1 },
        { 0.6, 0.6, 0.6 }, { 0.7, 0.9, 0.7 }, { 0.5, 0.9, 0.5 },
        { 0.8, 0.5, 0.8 }, { 0.6, 1.4, 0.6 },
    };
    float[<3>][INSTANCE_COUNT] colors = {
        { 0.75, 0.76, 0.78 },
        { 0.85, 0.35, 0.30 }, { 0.30, 0.60, 0.85 }, { 0.90, 0.75, 0.25 },
        { 0.40, 0.80, 0.45 }, { 0.75, 0.45, 0.85 }, { 0.90, 0.55, 0.30 },
        { 0.35, 0.75, 0.75 }, { 0.80, 0.80, 0.80 },
    };
    for (uint i = 0; i < INSTANCE_COUNT; i++) {
        usz base = (usz)i * 12;
        for (uint c = 0; c < 3; c++) {
            out[base + c]     = centers[i][c];
            out[base + 4 + c] = scales[i][c];
            out[base + 8 + c] = colors[i][c];
        }
        out[base + 3] = 0.0f;
        out[base + 7] = 0.0f;
        out[base + 11] = 1.0f;
    }
}

fn void write_lights(float* out, float time) {
    for (uint i = 0; i < abi::LIGHT_COUNT; i++) {
        float phase = (float)i / abi::LIGHT_COUNT * 6.2831853f;
        float orbit_radius = 3.0f + 3.5f * (float)(i % 4) / 4.0f;
        float speed = 0.4f + 0.15f * (float)(i % 3);
        float angle = phase + time * speed;
        usz base = (usz)i * 8;
        out[base]     = math::cos(angle) * orbit_radius;
        out[base + 1] = 0.6f + 1.8f * (float)((i * 7) % 5) / 5.0f;
        out[base + 2] = math::sin(angle) * orbit_radius;
        out[base + 3] = 4.5f;
        out[base + 4] = 0.5f + 0.5f * math::cos(phase);
        out[base + 5] = 0.5f + 0.5f * math::cos(phase + 2.094f);
        out[base + 6] = 0.5f + 0.5f * math::cos(phase + 4.189f);
        out[base + 7] = 1.0f;
    }
}

fn void write_matrix(gpu::Mat4f* out, sample_camera::Mat4 m) {
    for (uint i = 0; i < 16; i++) out.m[i] = m[i];
}

struct GBuffer {
    gpu::TextureHandle         albedo;
    gpu::TextureHandle         normal;
    gpu::TextureHandle         position;
    gpu::TextureHandle         depth;
    gpu::TextureView           albedo_view;
    gpu::TextureView           normal_view;
    gpu::TextureView           position_view;
    gpu::AttachmentViewHandle  albedo_attachment;
    gpu::AttachmentViewHandle  normal_attachment;
    gpu::AttachmentViewHandle  position_attachment;
    gpu::AttachmentViewHandle  depth_attachment;
    gpu::TextureIndex          albedo_index;
    gpu::TextureIndex          normal_index;
    gpu::TextureIndex          position_index;
    bool                       fresh;
}

fn gpu::TextureHandle? create_target(gpu::Device* device, uint width, uint height, gpu::Format format, ZString name) {
    gpu::TextureDesc desc = {
        .width      = width,
        .height     = height,
        .format     = format,
        .usage      = { .color_attach, .sampled },
        .access     = { .graphics },
        .debug_name = name,
    };
    return gpu::create_texture(device, &desc);
}

fn GBuffer? create_gbuffer(gpu::Device* device, uint width, uint height) {
    GBuffer g = {};
    defer catch destroy_gbuffer(device, &g);
    g.albedo   = create_target(device, width, height, gpu::Format.RGBA8_UNORM, "g_albedo")!;
    g.normal   = create_target(device, width, height, gpu::Format.RGBA16_FLOAT, "g_normal")!;
    g.position = create_target(device, width, height, gpu::Format.RGBA16_FLOAT, "g_position")!;
    gpu::TextureDesc depth_desc = {
        .width      = width,
        .height     = height,
        .format     = gpu::Format.D32_FLOAT,
        .usage      = { .depth_attach },
        .access     = { .graphics },
        .debug_name = "g_depth",
    };
    g.depth = gpu::create_texture(device, &depth_desc)!;
    g.albedo_view   = gpu::create_texture_view(device, g.albedo, null)!;
    g.normal_view   = gpu::create_texture_view(device, g.normal, null)!;
    g.position_view = gpu::create_texture_view(device, g.position, null)!;
    gpu::AttachmentViewDesc albedo_attachment_desc = { .texture = g.albedo };
    g.albedo_attachment = gpu::create_attachment_view(device, &albedo_attachment_desc)!;
    gpu::AttachmentViewDesc normal_attachment_desc = { .texture = g.normal };
    g.normal_attachment = gpu::create_attachment_view(device, &normal_attachment_desc)!;
    gpu::AttachmentViewDesc position_attachment_desc = { .texture = g.position };
    g.position_attachment = gpu::create_attachment_view(device, &position_attachment_desc)!;
    gpu::AttachmentViewDesc depth_attachment_desc = { .texture = g.depth };
    g.depth_attachment = gpu::create_attachment_view(device, &depth_attachment_desc)!;
    g.albedo_index   = g.albedo_view.index;
    g.normal_index   = g.normal_view.index;
    g.position_index = g.position_view.index;
    g.fresh = true;
    return g;
}

fn void destroy_gbuffer(gpu::Device* device, GBuffer* g) {
    (void)gpu::destroy_attachment_view(device, g.depth_attachment);
    (void)gpu::destroy_attachment_view(device, g.position_attachment);
    (void)gpu::destroy_attachment_view(device, g.normal_attachment);
    (void)gpu::destroy_attachment_view(device, g.albedo_attachment);
    (void)gpu::destroy_texture_view(device, g.position_view);
    (void)gpu::destroy_texture_view(device, g.normal_view);
    (void)gpu::destroy_texture_view(device, g.albedo_view);
    (void)gpu::destroy_texture(device, g.depth);
    (void)gpu::destroy_texture(device, g.position);
    (void)gpu::destroy_texture(device, g.normal);
    (void)gpu::destroy_texture(device, g.albedo);
}

fn int main(String[] args) {
    if (catch err = run(sample_args::parse_options(args))) {
        io::printfn("deferred_shading: FAIL (%s)", err);
        return 1;
    }
    io::printn("deferred_shading: PASS");
    return 0;
}

fn void? run(sample_args::Options options) {
    sample_window::SampleWindow window = sample_window::create_sample_window("gpu.c3l deferred shading", 1024, 600)!;
    defer sample_window::destroy_sample_window(&window);

    util::DeviceContextDesc desc = util::default_device_context_desc();
    desc.runtime.enable_vulkan_validation = true;
    desc.runtime.application_name = "deferred_shading";
    desc.create_surface = &sample_window::surface_factory;
    desc.surface_user_data = &window;
    sample_window::pixel_size(&window, &desc.swapchain.width, &desc.swapchain.height);
    desc.swapchain.present_mode = options.vsync ? gpu::PresentMode.FIFO : gpu::PresentMode.MAILBOX;
    desc.swapchain.debug_name = "deferred_swapchain";
    util::DeviceContext context = util::create_device_context(&desc)!;
    defer util::destroy_device_context(&context);
    defer (void)gpu::wait_swapchain_presentations(&context.device, context.swapchain);
    gpu::Device* device = &context.device;
    gpu::SwapchainHandle swapchain = context.swapchain;
    gpu::SwapchainInfo* swapchain_info = &context.swapchain_info;
    uint width = swapchain_info.width;
    uint height = swapchain_info.height;

    gpu::QueueRoles upload_access = { .graphics };
    sample_frame_upload::FrameUploadRing upload_ring =
        sample_frame_upload::create_frame_upload_ring(
            device:        device,
            slot_capacity: UPLOAD_BYTES_PER_SLOT,
            access:        upload_access,
            debug_name:    "deferred_root_upload",
        )!;
    defer (void)sample_frame_upload::destroy_frame_upload_ring(&upload_ring);

    GBuffer gbuffer;
    uint gbuffer_width;
    uint gbuffer_height;
    bool gbuffer_valid = false;
    if (!swapchain_info.dormant) {
        gbuffer = create_gbuffer(device, swapchain_info.width, swapchain_info.height)!;
        gbuffer_width = swapchain_info.width;
        gbuffer_height = swapchain_info.height;
        gbuffer_valid = true;
    }
    defer {
        if (gbuffer_valid) destroy_gbuffer(device, &gbuffer);
    }

    gpu::SamplerDesc sampler_desc = {
        .min_filter = gpu::Filter.NEAREST,
        .mag_filter = gpu::Filter.NEAREST,
        .address_u  = gpu::AddressMode.CLAMP_TO_EDGE,
        .address_v  = gpu::AddressMode.CLAMP_TO_EDGE,
        .address_w  = gpu::AddressMode.CLAMP_TO_EDGE,
    };
    gpu::SamplerIndex gbuffer_sampler = gpu::intern_sampler(device, &sampler_desc)!;

    gpu::AllocationDesc vertex_desc = {
        .size         = CUBE_VERTEX_COUNT * 32,
        .alignment    = 16,
        .memory_class = gpu::MemoryClass.CPU_WRITE,
        .access       = { .graphics },
        .debug_name   = "cube_vertices",
    };
    gpu::GpuAllocation vertex_allocation = gpu::allocate_memory(device, &vertex_desc)!;
    defer (void)gpu::free_allocation(device, &vertex_allocation);
    gpu::GpuSpan vertex_span = gpu::get_allocation_span(device, vertex_allocation);
    write_cube_vertices((float*)gpu::get_span_mapping(device, vertex_span).ptr);
    gpu::flush_mapped_span(device, vertex_span)!;
    gpu::GpuAddress vertex_address = gpu::get_span_address(device, vertex_span);

    gpu::AllocationDesc instances_desc = {
        .size         = INSTANCE_COUNT * 48,
        .alignment    = 16,
        .memory_class = gpu::MemoryClass.CPU_WRITE,
        .access       = { .graphics },
        .debug_name   = "instances",
    };
    gpu::GpuAllocation instances_allocation = gpu::allocate_memory(device, &instances_desc)!;
    defer (void)gpu::free_allocation(device, &instances_allocation);
    gpu::GpuSpan instances_span = gpu::get_allocation_span(device, instances_allocation);
    write_instances((float*)gpu::get_span_mapping(device, instances_span).ptr);
    gpu::flush_mapped_span(device, instances_span)!;
    gpu::GpuAddress instances_address = gpu::get_span_address(device, instances_span);

    gpu::Format[3] gbuffer_formats = {
        gpu::Format.RGBA8_UNORM,
        gpu::Format.RGBA16_FLOAT,
        gpu::Format.RGBA16_FLOAT,
    };
    gpu::ColorTargetState[3] gbuffer_color_targets = {
        gpu::color_blend_disabled(),
        gpu::color_blend_disabled(),
        gpu::color_blend_disabled(),
    };
    gpu::GraphicsPipelineDesc geom_pd = {
        .vertex_shader   = {
            .spirv                     = geometry::VERTEX_SPIRV[..],
            .entry_point               = geometry::VERTEX,
            .needs_scalar_block_layout = geometry::VERTEX_NEEDS_SCALAR_BLOCK_LAYOUT,
            .reflection                = &geometry::VERTEX_REFLECTION,
        },
        .fragment_shader = {
            .spirv                     = geometry::FRAGMENT_SPIRV[..],
            .entry_point               = geometry::FRAGMENT,
            .needs_scalar_block_layout = geometry::FRAGMENT_NEEDS_SCALAR_BLOCK_LAYOUT,
            .reflection                = &geometry::FRAGMENT_REFLECTION,
        },
        .color_formats   = gbuffer_formats[..],
        .depth_format    = gpu::Format.D32_FLOAT,
        .debug_name      = "gbuffer_pass",
    };
    gpu::PipelineHandle geom_pipe = gpu::create_graphics_pipeline(device, &geom_pd)!;
    defer (void)gpu::destroy_pipeline(device, geom_pipe);

    gpu::Format[1] swap_formats = { swapchain_info.format };
    gpu::ColorTargetState[1] swap_color_targets = {
        gpu::color_blend_disabled(),
    };
    gpu::GraphicsPipelineDesc resolve_pd = {
        .vertex_shader   = {
            .spirv                     = resolve::VERTEX_SPIRV[..],
            .entry_point               = resolve::VERTEX,
            .needs_scalar_block_layout = resolve::VERTEX_NEEDS_SCALAR_BLOCK_LAYOUT,
            .reflection                = &resolve::VERTEX_REFLECTION,
        },
        .fragment_shader = {
            .spirv                     = resolve::FRAGMENT_SPIRV[..],
            .entry_point               = resolve::FRAGMENT,
            .needs_scalar_block_layout = resolve::FRAGMENT_NEEDS_SCALAR_BLOCK_LAYOUT,
            .reflection                = &resolve::FRAGMENT_REFLECTION,
        },
        .color_formats   = swap_formats[..],
        .debug_name      = "resolve_pass",
    };
    gpu::PipelineHandle resolve_pipe;
    bool resolve_pipe_valid = false;
    if (!swapchain_info.dormant) {
        resolve_pipe = gpu::create_graphics_pipeline(device, &resolve_pd)!;
        resolve_pipe_valid = true;
    }
    defer {
        if (resolve_pipe_valid) (void)gpu::destroy_pipeline(device, resolve_pipe);
    }

    sample_camera::OrbitCamera camera = { .yaw = 0.7f, .pitch = 0.5f, .radius = 14.0f, .target = { 0, 0.8f, 0 } };
    sample_camera::Mat4 view_proj;

    long frame = 0;
    bool running = true;
    gpu::CompletionPoint last_graphics;
    defer {
        if (last_graphics.is_valid()) (void)gpu::wait_completion(last_graphics, ulong::max);
    }
    while (running) {
        sample_window::WindowEvents events = sample_window::pump_events(&window);
        if (events.quit) break;
        if (events.resized) {
            *swapchain_info = sample_window::recover_swapchain(device, swapchain, &window)!;
        }
        if (swapchain_info.dormant) {
            sample_window::throttle_dormant();
            continue;
        }

        bool pipeline_changed = !resolve_pipe_valid || swap_formats[0] != swapchain_info.format;
        bool gbuffer_changed = !gbuffer_valid
            || gbuffer_width != swapchain_info.width
            || gbuffer_height != swapchain_info.height;
        if (pipeline_changed || gbuffer_changed) {
            if (last_graphics.is_valid()) gpu::wait_completion(last_graphics, ulong::max)!;
        }
        if (pipeline_changed) {
            if (resolve_pipe_valid) gpu::destroy_pipeline(device, resolve_pipe)!;
            resolve_pipe_valid = false;
            swap_formats[0] = swapchain_info.format;
            resolve_pipe = gpu::create_graphics_pipeline(device, &resolve_pd)!;
            resolve_pipe_valid = true;
        }
        if (gbuffer_changed) {
            if (gbuffer_valid) destroy_gbuffer(device, &gbuffer);
            gbuffer_valid = false;
            gbuffer = create_gbuffer(device, swapchain_info.width, swapchain_info.height)!;
            gbuffer_width = swapchain_info.width;
            gbuffer_height = swapchain_info.height;
            gbuffer_valid = true;
        }
        width = swapchain_info.width;
        height = swapchain_info.height;
        view_proj = sample_camera::mul(
            sample_camera::perspective(1.0f, (float)width / (float)height, 0.1f, 100.0f),
            camera.view());

        gpu::AcquiredImage? acquired = gpu::acquire_next_image(
            device:     device,
            swapchain:  swapchain,
            timeout_ns: sample_window::FRAME_ACQUIRE_TIMEOUT_NS,
        );
        if (catch err = acquired) {
            if (err != gpu::WAIT_TIMEOUT && err != gpu::SWAPCHAIN_OUT_OF_DATE) return err~;
            if (err == gpu::SWAPCHAIN_OUT_OF_DATE) *swapchain_info = sample_window::recover_swapchain(device, swapchain, &window)!;
            continue;
        }

        gpu::AttachmentViewHandle color_view = acquired.attachment_view;

        sample_frame_upload::FrameUploadBatch upload_batch =
            sample_frame_upload::begin_frame_upload(&upload_ring)!;
        defer catch {
            if (upload_batch.ring != null) {
                sample_frame_upload::cancel_frame_upload(&upload_batch);
            }
        };
        gpu::GpuSpan lights_span = sample_frame_upload::alloc_frame_upload(
            batch:     &upload_batch,
            size:      abi::LIGHT_COUNT * Light::size,
            alignment: 16,
        )!;
        write_lights((float*)gpu::get_span_mapping(device, lights_span).ptr, (float)frame / 60.0f);
        gpu::GpuAddress lights_address = gpu::get_span_address(device, lights_span);

        gpu::GpuSpan geom_span = sample_frame_upload::alloc_frame_upload(
            batch:     &upload_batch,
            size:      GeometryRoot::size,
            alignment: 16,
        )!;
        GeometryRoot* geom_root = (GeometryRoot*)gpu::get_span_mapping(device, geom_span).ptr;
        write_matrix(&geom_root.view_proj, view_proj);
        geom_root.vertices  = { vertex_address };
        geom_root.instances = { instances_address };
        gpu::GpuAddress geometry_root_address = gpu::get_span_address(device, geom_span);

        float[<3>] cam_pos = camera.position();
        gpu::GpuSpan resolve_span = sample_frame_upload::alloc_frame_upload(
            batch:     &upload_batch,
            size:      ResolveRoot::size,
            alignment: 16,
        )!;
        ResolveRoot* resolve_root = (ResolveRoot*)gpu::get_span_mapping(device, resolve_span).ptr;
        resolve_root.camera_pos      = { cam_pos[0], cam_pos[1], cam_pos[2], 1.0f };
        resolve_root.lights           = { lights_address };
        resolve_root.albedo_target   = gbuffer.albedo_index;
        resolve_root.normal_target   = gbuffer.normal_index;
        resolve_root.position_target = gbuffer.position_index;
        resolve_root.gbuffer_sampler = gbuffer_sampler;
        resolve_root.light_count     = abi::LIGHT_COUNT;
        gpu::GpuAddress resolve_root_address = gpu::get_span_address(device, resolve_span);
        sample_frame_upload::flush_frame_upload(&upload_batch)!;

        gpu::CommandList cmd = gpu::begin_commands(&context.command_allocator)!;
        defer (void)gpu::discard_commands(&cmd);

        gpu::TextureHandle[3] color_targets = { gbuffer.albedo, gbuffer.normal, gbuffer.position };
        foreach (target : color_targets) {
            gpu::TextureState target_before = {
                .layout = gpu::TextureLayout.UNDEFINED,
            };
            if (!gbuffer.fresh) {
                target_before = gpu::sampled_at({ .fragment_shader });
            }
            gpu::TextureBarrier to_attach = {
                .texture = target,
                .before  = target_before,
                .after   = {
                    .layout = gpu::TextureLayout.COLOR_ATTACHMENT,
                    .stages = { .color_output },
                    .access = { .read, .write },
                },
            };
            gpu::cmd_texture_barrier(&cmd, &to_attach)!;
        }
        if (gbuffer.fresh) {
            gpu::TextureBarrier depth_init = {
                .texture = gbuffer.depth,
                .before  = { .layout = gpu::TextureLayout.UNDEFINED },
                .after   = {
                    .layout = gpu::TextureLayout.DEPTH_ATTACHMENT,
                    .stages = { .depth_output },
                    .access = { .read, .write },
                },
            };
            gpu::cmd_texture_barrier(&cmd, &depth_init)!;
            gbuffer.fresh = false;
        }

        gpu::ColorTargetDesc[3] gbuffer_colors = {
            {
                .view     = gbuffer.albedo_attachment,
                .load_op  = gpu::LoadOp.CLEAR,
                .store_op = gpu::StoreOp.STORE,
                .clear    = { .rgba = { 0, 0, 0, 0 } },
            },
            {
                .view     = gbuffer.normal_attachment,
                .load_op  = gpu::LoadOp.CLEAR,
                .store_op = gpu::StoreOp.STORE,
                .clear    = { .rgba = { 0, 0, 0, 0 } },
            },
            {
                .view     = gbuffer.position_attachment,
                .load_op  = gpu::LoadOp.CLEAR,
                .store_op = gpu::StoreOp.STORE,
                .clear    = { .rgba = { 0, 0, 0, 0 } },
            },
        };
        gpu::DepthTargetDesc gbuffer_depth = {
            .view     = gbuffer.depth_attachment,
            .load_op  = gpu::LoadOp.CLEAR,
            .store_op = gpu::StoreOp.STORE,
            .clear    = { .depth = 1.0f },
        };
        gpu::RenderPassDesc geometry_pass = { .colors = gbuffer_colors[..], .depth = &gbuffer_depth, .width = width, .height = height };
        gpu::GraphicsState geometry_graphics =
            gpu::render_geometry_state(geometry_pass.width, geometry_pass.height);
        geometry_graphics.depth = {
            .test_enable  = true,
            .write_enable = true,
            .compare      = gpu::CompareOp.LESS,
        };
        geometry_graphics.color.targets = gbuffer_color_targets[..];
        gpu::cmd_begin_render_pass(&cmd, &geometry_pass)!;
        gpu::cmd_bind_pipeline(&cmd, geom_pipe)!;
        gpu::cmd_set_graphics_state(&cmd, &geometry_graphics)!;
        gpu::cmd_draw(
            commands:       &cmd,
            vertex_root:    geometry_root_address,
            fragment_root:  geometry_root_address,
            vertex_count:   CUBE_VERTEX_COUNT,
            instance_count: INSTANCE_COUNT,
        )!;
        gpu::cmd_end_render_pass(&cmd)!;

        foreach (target : color_targets) {
            gpu::TextureBarrier to_read = {
                .texture = target,
                .before  = {
                    .layout = gpu::TextureLayout.COLOR_ATTACHMENT,
                    .stages = { .color_output },
                    .access = { .read, .write },
                },
                .after   = gpu::sampled_at({ .fragment_shader }),
            };
            gpu::cmd_texture_barrier(&cmd, &to_read)!;
        }

        gpu::TextureBarrier to_attach = gpu::texture_transition(
            texture: acquired.texture,
            before:  acquired.prior_state,
            after:   {
                .layout = gpu::TextureLayout.COLOR_ATTACHMENT,
                .stages = { .color_output },
                .access = { .read, .write },
            },
        );
        gpu::cmd_texture_barrier(&cmd, &to_attach)!;

        gpu::ColorTargetDesc[1] swap_colors = {{
            .view     = color_view,
            .load_op  = gpu::LoadOp.CLEAR,
            .store_op = gpu::StoreOp.STORE,
            .clear    = { .rgba = { 0, 0, 0, 1 } },
        }};
        gpu::RenderPassDesc resolve_pass = { .colors = swap_colors[..], .width = width, .height = height };
        gpu::GraphicsState resolve_graphics =
            gpu::render_geometry_state(resolve_pass.width, resolve_pass.height);
        resolve_graphics.color.targets = swap_color_targets[..];
        gpu::cmd_bind_pipeline(&cmd, resolve_pipe)!;
        gpu::cmd_begin_render_pass(&cmd, &resolve_pass)!;
        gpu::cmd_set_graphics_state(&cmd, &resolve_graphics)!;
        gpu::cmd_draw(
            commands:       &cmd,
            vertex_root:    resolve_root_address,
            fragment_root:  resolve_root_address,
            vertex_count:   3,
            instance_count: 1,
        )!;
        gpu::cmd_end_render_pass(&cmd)!;

        gpu::TextureBarrier to_present = gpu::texture_transition(
            texture: acquired.texture,
            before:  {
                .layout = gpu::TextureLayout.COLOR_ATTACHMENT,
                .stages = { .color_output },
                .access = { .read, .write },
            },
            after:   {
                .layout = gpu::TextureLayout.PRESENT,
            },
        );
        gpu::cmd_texture_barrier(&cmd, &to_present)!;
        gpu::ExecutableCommandList[1] lists = { gpu::end_commands(&cmd)! };
        defer (void)gpu::discard_executable_commands(&lists[0]);
        gpu::SubmitDesc submit = {
            .command_lists    = lists[..],
            .readiness        = acquired.readiness,
            .readiness_before = { .color_output },
        };
        last_graphics = gpu::submit(context.queue, &submit)!;
        sample_frame_upload::retire_frame_upload(&upload_batch, last_graphics);

        if (options.capture_frame(frame)) {
            sample_capture::capture_texture_png(
                allocator:           &context.command_allocator,
                producer_completion: last_graphics,
                src:         acquired.texture,
                width:       width,
                height:      height,
                format:      swapchain_info.format,
                from_state:  {
                    .layout = gpu::TextureLayout.PRESENT,
                },
                path:        options.screenshot_path,
            )!;
        }

        if (catch err = sample_window::present_when_ready(device, &acquired, last_graphics)) {
            if (err != gpu::SWAPCHAIN_OUT_OF_DATE) return err~;
            *swapchain_info = sample_window::recover_swapchain(device, swapchain, &window)!;
        }

        frame++;
        if (options.frames > 0 && frame >= options.frames) running = false;
    }

    if (last_graphics.is_valid()) gpu::wait_completion(last_graphics, ulong::max)!;
}
