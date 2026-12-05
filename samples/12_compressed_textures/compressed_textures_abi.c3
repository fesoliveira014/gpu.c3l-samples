// The shader types of the sample, written by hand. shaders/generated/compressed_textures_abi.glsl
// declares the same types for GLSL: change both together.
module compressed_textures;

import gpu;

struct SceneRoot {
    Mat4f        view_proj;
    GpuAddress   vertex_gpu;
    TextureIndex color_tex;
    TextureIndex gray_tex;
    SamplerIndex trilinear;
    uint         _pad0;
    uint         _pad1;
    uint         _pad2;
}
$assert SceneRoot::size == 96;
$assert $reflect(SceneRoot.view_proj).offset == 0;
$assert $reflect(SceneRoot.vertex_gpu).offset == 64;
$assert $reflect(SceneRoot.color_tex).offset == 72;
$assert $reflect(SceneRoot.gray_tex).offset == 76;
$assert $reflect(SceneRoot.trilinear).offset == 80;
$assert $reflect(SceneRoot._pad0).offset == 84;
$assert $reflect(SceneRoot._pad1).offset == 88;
$assert $reflect(SceneRoot._pad2).offset == 92;
