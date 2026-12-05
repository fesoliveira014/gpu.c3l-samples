// The shader types of the sample, written by hand. shaders/generated/multithreaded_recording_abi.glsl
// declares the same types for GLSL: change both together.
module multithreaded_recording;

import gpu;

struct QuadRoot {
    Vec4f rect;
    Vec4f color;
}
$assert QuadRoot::size == 32;
$assert $reflect(QuadRoot.rect).offset == 0;
$assert $reflect(QuadRoot.color).offset == 16;
