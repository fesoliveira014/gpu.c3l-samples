// The GLSL form of the shader types in ../../multithreaded_recording_abi.c3, written by hand.
// Change both together.
#ifndef MULTITHREADED_RECORDING_SHADER_ABI_GLSL
#define MULTITHREADED_RECORDING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require

layout(buffer_reference, std430, buffer_reference_align = 16) buffer QuadRoot {
    vec4 rect;
    vec4 color;
};

#endif
