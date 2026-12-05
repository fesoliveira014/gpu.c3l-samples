// The GLSL form of the shader types in ../../volume_texture_abi.c3, written by hand.
// Change both together.
#ifndef VOLUME_TEXTURE_SHADER_ABI_GLSL
#define VOLUME_TEXTURE_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require

layout(buffer_reference, std430, buffer_reference_align = 4) buffer VolumeRoot {
    uint volume_texture;
    uint volume_sampler;
    float time;
    float aspect;
};

#endif
