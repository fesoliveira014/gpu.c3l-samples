// The shader types of the sample, written by hand. shaders/generated/offscreen_abi.glsl
// declares the same types for GLSL: change both together.
module offscreen_triangle;

import gpu;

struct FragRoot {
    TextureIndex texture_index;
    SamplerIndex sampler_index;
    uint         _pad0;
    uint         _pad1;
}
$assert FragRoot::size == 16;
$assert $reflect(FragRoot.texture_index).offset == 0;
$assert $reflect(FragRoot.sampler_index).offset == 4;
$assert $reflect(FragRoot._pad0).offset == 8;
$assert $reflect(FragRoot._pad1).offset == 12;
