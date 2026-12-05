// The GLSL form of the shader types in ../../texture_filtering_abi.c3, written by hand.
// Change both together.
#ifndef TEXTURE_FILTERING_SHADER_ABI_GLSL
#define TEXTURE_FILTERING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

layout(buffer_reference, std430, buffer_reference_align = 16) buffer FilterRoot {
    vec4 view_proj_c0;
    vec4 view_proj_c1;
    vec4 view_proj_c2;
    vec4 view_proj_c3;
    uint64_t vertex_gpu;
    uint checker;
    uint nearest_smp;
    uint bilinear_smp;
    uint trilinear_smp;
    uint aniso_smp;
    float strip_width;
    uint _pad0;
    uint _pad1;
    uint _pad2;
    uint _pad3;
};

#endif
