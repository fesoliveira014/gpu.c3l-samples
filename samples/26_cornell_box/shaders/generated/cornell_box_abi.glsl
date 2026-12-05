// The GLSL form of the shader types in ../../cornell_box_abi.c3, written by hand.
// Change both together.
#ifndef CORNELL_BOX_SHADER_ABI_GLSL
#define CORNELL_BOX_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

layout(buffer_reference, std430, buffer_reference_align = 16) buffer CornellRoot {
    vec4 camera_position;
    vec4 camera_forward;
    vec4 camera_right;
    vec4 camera_up;
    vec4 light_min;
    vec4 light_max;
    vec4 light_radiance;
    uint64_t vertex_gpu;
    uint64_t material_gpu;
    uint output_texture;
    uint tlas;
    uint width;
    uint height;
    uint sample_index;
    uint seed;
    uint _pad0;
    uint _pad1;
};

layout(buffer_reference, std430, buffer_reference_align = 4) buffer DisplayRoot {
    uint output_texture;
    uint heap_sampler;
    uint _pad0;
    uint _pad1;
};

#endif
