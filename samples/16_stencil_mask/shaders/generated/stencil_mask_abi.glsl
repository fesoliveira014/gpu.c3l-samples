// The GLSL form of the shader types in ../../stencil_mask_abi.c3, written by hand.
// Change both together.
#ifndef STENCIL_MASK_SHADER_ABI_GLSL
#define STENCIL_MASK_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require

const uint FILL_INSIDE = 0u;
const uint FILL_OUTSIDE = 1u;
const uint STAR_SEGMENTS = 96u;
const uint STAR_VERTEX_COUNT = 288u;

layout(buffer_reference, std430, buffer_reference_align = 4) buffer MaskRoot {
    float time;
    float aspect;
    uint fill_mode;
    uint stencil_texture;
    uint width;
    uint height;
    uint _pad0;
    uint _pad1;
};

#endif
