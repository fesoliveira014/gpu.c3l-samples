// The GLSL form of the shader types in ../../texture_streaming_abi.c3, written by hand.
// Change both together.
#ifndef STREAMING_SHADER_ABI_GLSL
#define STREAMING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint SLOT_COUNT = 4u;

layout(buffer_reference, std430, buffer_reference_align = 8) buffer StreamRoot {
    uint64_t output_gpu;
    uint base;
    uint sampler_index;
    uint count;
    uint _pad0;
};

#endif
