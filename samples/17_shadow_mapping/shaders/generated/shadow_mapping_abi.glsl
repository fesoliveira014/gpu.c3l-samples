// The GLSL form of the shader types in ../../shadow_mapping_abi.c3, written by hand.
// Change both together.
#ifndef SHADOW_MAPPING_SHADER_ABI_GLSL
#define SHADOW_MAPPING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint SHADOW_MAP_SIZE = 2048u;

layout(buffer_reference, std430, buffer_reference_align = 16) buffer ShadowPassRoot {
    vec4 light_vp_c0;
    vec4 light_vp_c1;
    vec4 light_vp_c2;
    vec4 light_vp_c3;
    uint64_t vertex_gpu;
    uint64_t instances_gpu;
};

layout(buffer_reference, std430, buffer_reference_align = 16) buffer ScenePassRoot {
    vec4 view_proj_c0;
    vec4 view_proj_c1;
    vec4 view_proj_c2;
    vec4 view_proj_c3;
    vec4 light_vp_c0;
    vec4 light_vp_c1;
    vec4 light_vp_c2;
    vec4 light_vp_c3;
    vec4 light_dir;
    uint64_t vertex_gpu;
    uint64_t instances_gpu;
    uint shadow_map;
    uint shadow_sampler;
    uint _pad0;
    uint _pad1;
};

#endif
