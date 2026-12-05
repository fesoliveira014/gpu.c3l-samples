// The GLSL form of the shader types in ../../deferred_shading_abi.c3, written by hand.
// Change both together.
#ifndef DEFERRED_SHADING_SHADER_ABI_GLSL
#define DEFERRED_SHADING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint LIGHT_COUNT = 16u;

layout(buffer_reference, std430, buffer_reference_align = 16) buffer GeometryRoot {
    vec4 view_proj_c0;
    vec4 view_proj_c1;
    vec4 view_proj_c2;
    vec4 view_proj_c3;
    uint64_t vertex_gpu;
    uint64_t instances_gpu;
};

layout(buffer_reference, std430, buffer_reference_align = 16) buffer ResolveRoot {
    vec4 camera_pos;
    uint64_t lights_gpu;
    uint albedo_target;
    uint normal_target;
    uint position_target;
    uint gbuffer_sampler;
    uint light_count;
    uint _pad0;
    uint _pad1;
    uint _pad2;
    uint _pad3;
    uint _pad4;
};

#endif
