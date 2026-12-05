// The GLSL form of the shader types in ../../skybox_abi.c3, written by hand.
// Change both together.
#ifndef SKYBOX_SHADER_ABI_GLSL
#define SKYBOX_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require

const uint FACE_COUNT = 6u;

layout(buffer_reference, std430, buffer_reference_align = 16) buffer SkyRoot {
    vec4 camera_pos;
    vec4 camera_right;
    vec4 camera_up;
    vec4 camera_forward;
    uint cube;
    uint cube_sampler;
    uint face_sampler;
    uint mip_count;
    uint faces[6];
    float time;
    uint _pad0;
};

#endif
