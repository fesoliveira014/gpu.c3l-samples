// The GLSL form of the shader types in ../../image_processing_abi.c3, written by hand.
// Change both together.
#ifndef IMAGE_PROCESSING_SHADER_ABI_GLSL
#define IMAGE_PROCESSING_SHADER_ABI_GLSL

#extension GL_EXT_buffer_reference : require
#extension GL_EXT_buffer_reference2 : require
#extension GL_EXT_shader_explicit_arithmetic_types_int64 : require

const uint IMAGE_SIZE = 512u;
const uint GEN_TILE = 16u;
const uint BLUR_TILE = 64u;
const uint BLUR_RADIUS = 8u;
const uint HISTOGRAM_BINS = 256u;

layout(buffer_reference, std430, buffer_reference_align = 4) buffer GenerateRoot {
    uint target;
    uint size;
    float seed;
    uint _pad0;
};

layout(buffer_reference, std430, buffer_reference_align = 4) buffer BlurRoot {
    uint src;
    uint dst;
    uint size;
    uint horizontal;
};

layout(buffer_reference, std430, buffer_reference_align = 8) buffer HistogramRoot {
    uint64_t bins_gpu;
    uint src;
    uint size;
};

#endif
