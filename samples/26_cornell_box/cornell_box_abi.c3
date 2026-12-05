// The shader types of the sample, written by hand. shaders/generated/cornell_box_abi.glsl
// declares the same types for GLSL: change both together.
module cornell_box;

import gpu;

struct CornellRoot {
    Vec4f                      camera_position;
    Vec4f                      camera_forward;
    Vec4f                      camera_right;
    Vec4f                      camera_up;
    Vec4f                      light_min;
    Vec4f                      light_max;
    Vec4f                      light_radiance;
    GpuAddress                 vertex_gpu;
    GpuAddress                 material_gpu;
    TextureIndex               output_texture;
    AccelerationStructureIndex tlas;
    uint                       width;
    uint                       height;
    uint                       sample_index;
    uint                       seed;
    uint                       _pad0;
    uint                       _pad1;
}
$assert CornellRoot::size == 160;
$assert $reflect(CornellRoot.camera_position).offset == 0;
$assert $reflect(CornellRoot.camera_forward).offset == 16;
$assert $reflect(CornellRoot.camera_right).offset == 32;
$assert $reflect(CornellRoot.camera_up).offset == 48;
$assert $reflect(CornellRoot.light_min).offset == 64;
$assert $reflect(CornellRoot.light_max).offset == 80;
$assert $reflect(CornellRoot.light_radiance).offset == 96;
$assert $reflect(CornellRoot.vertex_gpu).offset == 112;
$assert $reflect(CornellRoot.material_gpu).offset == 120;
$assert $reflect(CornellRoot.output_texture).offset == 128;
$assert $reflect(CornellRoot.tlas).offset == 132;
$assert $reflect(CornellRoot.width).offset == 136;
$assert $reflect(CornellRoot.height).offset == 140;
$assert $reflect(CornellRoot.sample_index).offset == 144;
$assert $reflect(CornellRoot.seed).offset == 148;
$assert $reflect(CornellRoot._pad0).offset == 152;
$assert $reflect(CornellRoot._pad1).offset == 156;

struct DisplayRoot {
    TextureIndex output_texture;
    SamplerIndex heap_sampler;
    uint         _pad0;
    uint         _pad1;
}
$assert DisplayRoot::size == 16;
$assert $reflect(DisplayRoot.output_texture).offset == 0;
$assert $reflect(DisplayRoot.heap_sampler).offset == 4;
$assert $reflect(DisplayRoot._pad0).offset == 8;
$assert $reflect(DisplayRoot._pad1).offset == 12;
