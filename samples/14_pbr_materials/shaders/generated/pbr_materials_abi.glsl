// The GLSL form of the shader types in ../../pbr_materials_abi.c3, written by hand.
// Change both together.
#ifndef PBR_MATERIALS_SHADER_ABI_GLSL
#define PBR_MATERIALS_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint MATERIAL_COUNT = 49u;

struct SphereInstance {
    vec4 pos_scale;
    uint material;
    uint _pad0;
    uint _pad1;
    uint _pad2;
};

struct Material {
    vec4 base_color;
    float roughness;
    float metallic;
    uint albedo_tex;
    uint _pad0;
};

layout(buffer_reference, std430, buffer_reference_align = 16) buffer PbrRoot {
    vec4 view_proj_c0;
    vec4 view_proj_c1;
    vec4 view_proj_c2;
    vec4 view_proj_c3;
    vec4 camera_pos;
    uint64_t vertex_gpu;
    uint64_t instances_gpu;
    uint64_t materials_gpu;
    uint albedo_sampler;
    uint _pad0;
    uint _pad1;
    uint _pad2;
    uint _pad3;
    uint _pad4;
};

#endif
