// The GLSL form of the shader types in ../../particle_sim_abi.c3, written by hand.
// Change both together.
#ifndef PARTICLE_SIM_SHADER_ABI_GLSL
#define PARTICLE_SIM_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint PARTICLE_COUNT = 65536u;
const uint SIM_TILE = 256u;

layout(buffer_reference, std430, buffer_reference_align = 8) buffer SimRoot {
    uint64_t read_gpu;
    uint64_t write_gpu;
    uint count;
    float dt;
    float time;
    uint _pad0;
};

layout(buffer_reference, std430, buffer_reference_align = 16) buffer ParticleDrawRoot {
    vec4 view_proj_c0;
    vec4 view_proj_c1;
    vec4 view_proj_c2;
    vec4 view_proj_c3;
    uint64_t particles_gpu;
    float aspect;
    float quad_size;
    uint _pad0;
    uint _pad1;
    uint _pad2;
    uint _pad3;
};

#endif
