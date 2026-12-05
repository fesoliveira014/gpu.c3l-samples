// The GLSL form of the shader types in ../../pipeline_cache_timing_abi.c3, written by hand.
// Change both together.
#ifndef PIPELINE_CACHE_TIMING_SHADER_ABI_GLSL
#define PIPELINE_CACHE_TIMING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint CACHE_COMPUTE_WORKGROUP = 64u;

layout(buffer_reference, std430, buffer_reference_align = 16) buffer QuadRoot {
    vec4 rect;
    vec4 color;
};

layout(buffer_reference, std430, buffer_reference_align = 8) buffer ScaleRoot {
    uint64_t input_gpu;
    uint64_t output_gpu;
    uint count;
    uint _pad0;
};

#endif
