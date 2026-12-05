# pbr_materials

![pbr_materials](screenshots/pbr_materials.png)

A 7x7 sphere grid rendered in one instanced draw. Roughness varies by column
and metallic response varies by row.

It demonstrates:

- `MaterialIndex`, `SphereInstance`, and `Material` declared one time in `shaders/abi.c3i`,
  which the program and the c3sl shaders both read.
- Root-addressed instance and material tables in `CPU_WRITE` allocations.
- Per-material bindless `TextureIndex` selection.
- Cook-Torrance shading and a CPU-generated non-indexed sphere mesh.

```sh
c3c build pbr_materials
./build/pbr_materials [--frames N] [--no-vsync] [--screenshot out.png]
```
