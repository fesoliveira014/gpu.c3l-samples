// The GLSL form of the shader types in ../../hello_triangle_abi.c3, written by hand.
// Change both together.
#ifndef TRIANGLE_SHADER_ABI_GLSL
#define TRIANGLE_SHADER_ABI_GLSL

#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

layout(push_constant) uniform TriangleRoot {
    uint64_t vertex_root_gpu;
    uint64_t fragment_root_gpu;
    layout(offset = 16) uint texture_index;
    layout(offset = 20) uint sampler_index;
    layout(offset = 24) float pulse;
    layout(offset = 28) uint _pad0;
} pc;

#endif
