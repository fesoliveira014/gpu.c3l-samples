// The GLSL form of the shader types in ../../frustum_culling_abi.c3, written by hand.
// Change both together.
#ifndef FRUSTUM_CULLING_SHADER_ABI_GLSL
#define FRUSTUM_CULLING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint INSTANCE_COUNT = 4096u;
const uint CULL_TILE = 256u;

layout(buffer_reference, std430, buffer_reference_align = 16) buffer CullRoot {
    vec4 planes[6];
    uint64_t instances_gpu;
    uint64_t args_gpu;
    uint64_t stats_gpu;
    uint count;
    uint _pad0;
};

layout(buffer_reference, std430, buffer_reference_align = 16) buffer SceneDrawRoot {
    mat4 view_proj;
    uint64_t instances_gpu;
    uint64_t vertex_gpu;
};

#endif
