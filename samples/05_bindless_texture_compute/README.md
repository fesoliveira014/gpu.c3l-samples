# bindless_texture_compute

Headless bindless descriptor-heap sample. Application code uses no descriptor
sets.

## Flow

1. Register one sampled/storage texture, intern one nearest sampler, and
   publish it to the strict heap.
2. The first dispatch writes a coordinate pattern through
   `shader::store_storage(TextureIndex, ...)`.
3. A texture barrier orders the write against sampled reads.
4. The second dispatch samples through `shader::sample_2d(TextureIndex,
   SamplerIndex, uv)` into a `CPU_READ` allocation through its span address.
5. A host barrier and mapping invalidation precede verification.

Both shaders are c3sl modules (`shaders/heap_write.c3sl`, `shaders/heap_sample.c3sl`)
that read the roots declared one time in `shaders/abi.c3i`. They receive heap
indices through a root struct.

Run from the repository root:

```sh
python3 scripts/build_shaders.py
c3c run bindless_texture_compute
```
