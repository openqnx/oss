# Box2D: 2D rigid body physics (version 3, the C API). The library only:
# samples need OpenGL, GLFW and Dear ImGui sources that upstream's build
# downloads; the unit tests test internal functions.
# On x86_64 it is compiled for SSE2 and uses AVX2 when the processor has it
# (checked when a world is made); on aarch64 it uses NEON.
VERSION=3.2.0; GIT=https://github.com/erincatto/box2d.git; REF=v3.2.0
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBOX2D_SAMPLES=OFF -DBOX2D_BENCHMARKS=OFF
                   -DBOX2D_DOCS=OFF -DBOX2D_UNIT_TESTS=OFF -DBOX2D_VALIDATE=OFF )
# Deterministic results need -ffp-contract=off (no fused multiply-add).
# Upstream adds it for the compiler IDs GNU and Clang; CMake calls the QNX
# compiler driver, which is GCC, "QCC".
CMAKE_ARGS_EXTRA+=( "-DCMAKE_C_FLAGS=-ffp-contract=off $QNX_PREFIX_MAP_FLAGS" )
