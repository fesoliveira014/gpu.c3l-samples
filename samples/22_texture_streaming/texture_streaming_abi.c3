// The shader types of the sample, written by hand. shaders/generated/texture_streaming_abi.glsl
// declares the same types for GLSL: change both together.
module texture_streaming;

import gpu;

const uint SLOT_COUNT = 4;

struct StreamRoot {
    GpuAddress   output_gpu;
    TextureIndex base;
    SamplerIndex sampler_index;
    uint         count;
    uint         _pad0;
}
$assert StreamRoot::size == 24;
$assert $reflect(StreamRoot.output_gpu).offset == 0;
$assert $reflect(StreamRoot.base).offset == 8;
$assert $reflect(StreamRoot.sampler_index).offset == 12;
$assert $reflect(StreamRoot.count).offset == 16;
$assert $reflect(StreamRoot._pad0).offset == 20;
