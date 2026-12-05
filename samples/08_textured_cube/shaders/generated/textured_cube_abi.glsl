// The GLSL form of the shader types in ../../textured_cube_abi.c3, written by hand.
// Change both together.
#ifndef TEXTURED_CUBE_SHADER_ABI_GLSL
#define TEXTURED_CUBE_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

layout(buffer_reference, std430, buffer_reference_align = 16) buffer SceneRoot {
    vec4 view_proj_c0;
    vec4 view_proj_c1;
    vec4 view_proj_c2;
    vec4 view_proj_c3;
    vec4 model_c0;
    vec4 model_c1;
    vec4 model_c2;
    vec4 model_c3;
    uint64_t vertex_gpu;
    uint albedo_texture;
    uint albedo_sampler;
    float time;
    uint _pad0;
    uint _pad1;
    uint _pad2;
};

#endif
