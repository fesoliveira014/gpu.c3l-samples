# bindless_stress

Headless descriptor-heap stress with 8,192 textures and repeated slot churn.
Every sampled payload is verified after initial fill and after each recycle batch.

It exercises:

- Explicit texture-heap and texture-object capacities at device creation.
- Root-addressed index data and bindless sampling across the full heap.
- Twenty-four churn frames that replace 256 textures and descriptors each.
- Completion-gated descriptor retirement while descriptors churn.

The root is declared one time in `shaders/abi.c3i`. The program and the c3sl
shader `shaders/verify.c3sl` read that declaration.

Timings are advisory; any payload mismatch or capacity error fails the run.

```sh
c3c build bindless_stress
./build/bindless_stress
```
