// The GLSL form of the shader types in ../../present_mode_explorer_abi.c3, written by hand.
// Change both together.
#ifndef PRESENT_MODE_EXPLORER_SHADER_ABI_GLSL
#define PRESENT_MODE_EXPLORER_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require

layout(buffer_reference, std430, buffer_reference_align = 16) buffer ExplorerRoot {
    vec4 params;
};

#endif
