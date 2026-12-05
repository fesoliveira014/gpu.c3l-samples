// The GLSL form of the shader types in ../../compressed_textures_abi.c3, written by hand.
// Change both together.
#ifndef COMPRESSED_TEXTURES_SHADER_ABI_GLSL
#define COMPRESSED_TEXTURES_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

layout(buffer_reference, std430, buffer_reference_align = 16) buffer SceneRoot {
    mat4 view_proj;
    uint64_t vertex_gpu;
    uint color_tex;
    uint gray_tex;
    uint trilinear;
    uint _pad0;
    uint _pad1;
    uint _pad2;
};

#endif
