// The shader types of the sample, written by hand. shaders/generated/volume_texture_abi.glsl
// declares the same types for GLSL: change both together.
module volume_texture;

import gpu;

struct VolumeRoot {
    TextureIndex volume_texture;
    SamplerIndex volume_sampler;
    float        time;
    float        aspect;
}
$assert VolumeRoot::size == 16;
$assert $reflect(VolumeRoot.volume_texture).offset == 0;
$assert $reflect(VolumeRoot.volume_sampler).offset == 4;
$assert $reflect(VolumeRoot.time).offset == 8;
$assert $reflect(VolumeRoot.aspect).offset == 12;
