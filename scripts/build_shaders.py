#!/usr/bin/env python3
"""Compile the GLSL shaders of every sample.

Builds the gpu_shaders tool vendored in lib/gpu.c3l, then runs it once per
sample directory under samples/: every <sample>/shaders/*.glsl compiles to
.spv beside it. The shader types of a sample are written by hand: the C3 form
in <sample>/<name>_abi.c3 and the GLSL form in
<sample>/shaders/generated/<name>_abi.glsl. Set C3C or GLSLC to point at
specific binaries.
"""

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SAMPLES_DIR = ROOT / "samples"
TOOL_DIR = ROOT / "lib" / "gpu.c3l" / "tools" / "gpu_shaders"


def tool_binary():
    exe = TOOL_DIR / "build" / "gpu_shaders.exe"
    return exe if exe.exists() else TOOL_DIR / "build" / "gpu_shaders"


def build_tool():
    c3c = shutil.which(os.environ.get("C3C", "c3c"))
    if c3c is None:
        sys.exit("build_shaders: c3c not found (set C3C or add it to PATH)")
    subprocess.run(
        [c3c, "build", "gpu_shaders", "--path", str(TOOL_DIR)],
        check=True,
        stdout=subprocess.DEVNULL,
    )
    return tool_binary()


def main():
    tool = build_tool()
    for sample in sorted(p for p in SAMPLES_DIR.iterdir() if (p / "shaders").is_dir()):
        subprocess.run([str(tool), "--shader-dir", str(sample / "shaders")], check=True, cwd=ROOT)


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
