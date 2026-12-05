# frustum_culling

![frustum_culling](screenshots/frustum_culling.png)

Compute-culls 4,096 cubes and feeds one indirect multi-draw.

It demonstrates:

- CPU frustum-plane extraction passed through a culling root as a `float[<4>][6]` array; the draw root carries a `c3sl::Mat4f`.
- One declaration of the roots in `shaders/abi.c3i`, read by the program and by the c3sl shaders `shaders/cull.c3sl` and `shaders/scene.c3sl`.
- GPU-written indirect commands in a `GPU_PRIVATE` span.
- A compute-to-indirect barrier before drawing.
- Periodic `CPU_READ` statistics with host invalidation and bounds checks.

```sh
c3c run frustum_culling -- --frames 120 --screenshot culling.png
```
