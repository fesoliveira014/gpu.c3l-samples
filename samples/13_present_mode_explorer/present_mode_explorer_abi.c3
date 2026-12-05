// The shader types of the sample, written by hand. shaders/generated/present_mode_explorer_abi.glsl
// declares the same types for GLSL: change both together.
module present_mode_explorer;

import gpu;

struct ExplorerRoot {
    Vec4f params;
}
$assert ExplorerRoot::size == 16;
$assert $reflect(ExplorerRoot.params).offset == 0;
