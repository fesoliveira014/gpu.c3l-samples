// The GLSL form of the shader types in ../../bindless_stress_abi.c3, written by hand.
// Change both together.
#ifndef BINDLESS_STRESS_SHADER_ABI_GLSL
#define BINDLESS_STRESS_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint VERIFY_WORKGROUP = 64u;

layout(buffer_reference, std430, buffer_reference_align = 8) buffer StressRoot {
    uint64_t indices_gpu;
    uint64_t output_gpu;
    uint heap_sampler;
    uint count;
    uint _pad0;
    uint _pad1;
};

#endif
