// The shader types of the sample, written by hand. shaders/generated/skybox_abi.glsl
// declares the same types for GLSL: change both together.
module skybox;

import gpu;

const uint FACE_COUNT = 6;

struct SkyRoot {
    Vec4f           camera_pos;
    Vec4f           camera_right;
    Vec4f           camera_up;
    Vec4f           camera_forward;
    TextureIndex    cube;
    SamplerIndex    cube_sampler;
    SamplerIndex    face_sampler;
    uint            mip_count;
    TextureIndex[6] faces;
    float           time;
    uint            _pad0;
}
$assert SkyRoot::size == 112;
$assert $reflect(SkyRoot.camera_pos).offset == 0;
$assert $reflect(SkyRoot.camera_right).offset == 16;
$assert $reflect(SkyRoot.camera_up).offset == 32;
$assert $reflect(SkyRoot.camera_forward).offset == 48;
$assert $reflect(SkyRoot.cube).offset == 64;
$assert $reflect(SkyRoot.cube_sampler).offset == 68;
$assert $reflect(SkyRoot.face_sampler).offset == 72;
$assert $reflect(SkyRoot.mip_count).offset == 76;
$assert $reflect(SkyRoot.faces).offset == 80;
$assert $reflect(SkyRoot.time).offset == 104;
$assert $reflect(SkyRoot._pad0).offset == 108;
