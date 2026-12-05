// The shader types of the sample, written by hand. shaders/generated/hello_triangle_abi.glsl
// declares the same types for GLSL: change both together.
module hello_triangle_sdl;

import gpu;

struct TriangleRoot @packed {
    TextureIndex texture_index;
    SamplerIndex sampler_index;
    float        pulse;
    uint         _pad0;
}
$assert TriangleRoot::size == 16;
$assert $reflect(TriangleRoot.texture_index).offset == 0;
$assert $reflect(TriangleRoot.sampler_index).offset == 4;
$assert $reflect(TriangleRoot.pulse).offset == 8;
$assert $reflect(TriangleRoot._pad0).offset == 12;
$assert TriangleRoot::size <= 112;
