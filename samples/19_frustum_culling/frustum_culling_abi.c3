// The shader types of the sample, written by hand. shaders/generated/frustum_culling_abi.glsl
// declares the same types for GLSL: change both together.
module frustum_culling;

import gpu;

const uint INSTANCE_COUNT = 4096;
const uint CULL_TILE = 256;

struct CullRoot {
    Vec4f[6]   planes;
    GpuAddress instances_gpu;
    GpuAddress args_gpu;
    GpuAddress stats_gpu;
    uint       count;
    uint       _pad0;
}
$assert CullRoot::size == 128;
$assert $reflect(CullRoot.planes).offset == 0;
$assert $reflect(CullRoot.instances_gpu).offset == 96;
$assert $reflect(CullRoot.args_gpu).offset == 104;
$assert $reflect(CullRoot.stats_gpu).offset == 112;
$assert $reflect(CullRoot.count).offset == 120;
$assert $reflect(CullRoot._pad0).offset == 124;

struct SceneDrawRoot {
    Mat4f      view_proj;
    GpuAddress instances_gpu;
    GpuAddress vertex_gpu;
}
$assert SceneDrawRoot::size == 80;
$assert $reflect(SceneDrawRoot.view_proj).offset == 0;
$assert $reflect(SceneDrawRoot.instances_gpu).offset == 64;
$assert $reflect(SceneDrawRoot.vertex_gpu).offset == 72;
