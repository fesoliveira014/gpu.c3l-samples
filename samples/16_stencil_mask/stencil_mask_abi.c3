// The shader types of the sample, written by hand. shaders/generated/stencil_mask_abi.glsl
// declares the same types for GLSL: change both together.
module stencil_mask;

import gpu;

const uint FILL_INSIDE = 0;
const uint FILL_OUTSIDE = 1;
const uint STAR_SEGMENTS = 96;
const uint STAR_VERTEX_COUNT = 288;

struct MaskRoot {
    float        time;
    float        aspect;
    uint         fill_mode;
    TextureIndex stencil_texture;
    uint         width;
    uint         height;
    uint         _pad0;
    uint         _pad1;
}
$assert MaskRoot::size == 32;
$assert $reflect(MaskRoot.time).offset == 0;
$assert $reflect(MaskRoot.aspect).offset == 4;
$assert $reflect(MaskRoot.fill_mode).offset == 8;
$assert $reflect(MaskRoot.stencil_texture).offset == 12;
$assert $reflect(MaskRoot.width).offset == 16;
$assert $reflect(MaskRoot.height).offset == 20;
$assert $reflect(MaskRoot._pad0).offset == 24;
$assert $reflect(MaskRoot._pad1).offset == 28;
