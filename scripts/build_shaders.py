#!/usr/bin/env python3
"""Compile the c3sl shaders of every sample.

Builds c3slc from the c3sl checkout that gpu.c3l pins (lib/gpu.c3l/lib/c3sl),
then compiles every <sample>/shaders/*.c3sl. c3slc writes one SPIR-V file for
each entry point and one C3 binding for each shader module into
<sample>/shaders/generated/. The shader types of a sample are declared one
time, in <sample>/shaders/*.c3i: the program and the shaders read the same
file.

With --check, the script also runs the C3 type checker over the shader files
of every sample, because each c3sl file must be valid C3. Set C3C to point at
a specific c3c binary.
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SAMPLES_DIR = ROOT / "samples"
GPU_ROOT = ROOT / "lib" / "gpu.c3l"
C3SL_ROOT = GPU_ROOT / "lib" / "c3sl"
C3SL_LIBRARY = C3SL_ROOT / "lib" / "c3sl.c3l"


def find_c3c():
    c3c = shutil.which(os.environ.get("C3C", "c3c"))
    if c3c is None:
        sys.exit("build_shaders: c3c not found (set C3C or add it to PATH)")
    return c3c


def build_c3slc(c3c):
    subprocess.run([c3c, "build", "c3slc", "--path", str(C3SL_ROOT)], check=True, stdout=subprocess.DEVNULL)
    exe = C3SL_ROOT / "build" / "c3slc.exe"
    return exe if exe.exists() else C3SL_ROOT / "build" / "c3slc"


def shader_dirs():
    return sorted(p / "shaders" for p in SAMPLES_DIR.iterdir() if any((p / "shaders").glob("*.c3sl")))


def compile_shaders(c3slc, shader_dir):
    out_dir = shader_dir / "generated"
    out_dir.mkdir(exist_ok=True)
    shaders = sorted(shader_dir.glob("*.c3sl"))
    subprocess.run(
        [
            str(c3slc), "-o", str(out_dir), "-I", str(C3SL_LIBRARY), "-I", str(GPU_ROOT / "gpu"),
            "-I", str(shader_dir), *[str(s) for s in shaders],
        ],
        check=True,
    )
    for shader in shaders:
        print(f"compiled {shader.relative_to(ROOT).as_posix()}")


def type_check(c3c, shader_dir):
    # c3c reads only .c3 and .c3i files, so each .c3sl file is checked as a .c3 copy.
    with tempfile.TemporaryDirectory() as temp:
        copies = []
        # gpu::shader, the texture heap module of gpu.c3l, is itself a c3sl file.
        for shader in [GPU_ROOT / "gpu" / "shader" / "heap.c3sl", *sorted(shader_dir.glob("*.c3sl"))]:
            copy = Path(temp) / (shader.stem + "_c3sl.c3")
            shutil.copyfile(shader, copy)
            copies.append(str(copy))
        shared = [str(p) for p in sorted(shader_dir.glob("*.c3i"))]
        subprocess.run(
            [
                c3c, "compile", "-C", "-D", "C3SL",
                "--libdir", str(GPU_ROOT.parent), "--libdir", str(GPU_ROOT / "lib"),
                "--libdir", str(C3SL_ROOT / "lib"),
                "--lib", "gpu", "--lib", "vk", "--lib", "vma", "--lib", "spvreflect", "--lib", "c3sl",
                *shared, *copies,
            ],
            check=True,
            cwd=temp,
            stdout=subprocess.DEVNULL,
        )
    print(f"type-checked {shader_dir.relative_to(ROOT).as_posix()}")


def main():
    parser = argparse.ArgumentParser(description="Compile the c3sl shaders of every sample.")
    parser.add_argument("--check", action="store_true", help="also run the C3 type checker over the shader files")
    args = parser.parse_args()
    c3c = find_c3c()
    c3slc = build_c3slc(c3c)
    for shader_dir in shader_dirs():
        compile_shaders(c3slc, shader_dir)
        if args.check:
            type_check(c3c, shader_dir)


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
