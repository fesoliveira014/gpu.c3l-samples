// The GLSL form of the shader types in ../../mesh_shading_abi.c3, written by hand.
// Change both together.
#ifndef MESH_SHADER_ABI_GLSL
#define MESH_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require

const uint COLUMNS = 8u;
const uint ROWS = 6u;
const uint MESHLETS_PER_TASK = 4u;
const uint HEX_VERTICES = 7u;
const uint HEX_TRIANGLES = 6u;

layout(buffer_reference, std430, buffer_reference_align = 4) buffer MeshRoot {
    uint first_meshlet;
    uint meshlet_count;
    float time;
    float aspect;
};

layout(buffer_reference, std430, buffer_reference_align = 16) buffer FragRoot {
    vec4 tint;
};

#endif
