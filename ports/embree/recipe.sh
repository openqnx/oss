# Embree: ray tracing kernels (BVH build and ray/scene intersection) for the
# CPU. Threads through oneTBB.
# x86_64: SSE2, SSE4.2, AVX and AVX2 kernels in one library, chosen by the
# processor at run time. AVX-512 and APX are left out: each multiplies the
# library's size for processors that QNX targets rarely have. aarch64: NEON.
# Off: tutorials (GLFW, OpenGL), the ISPC interface (needs Intel's ispc
# compiler) and SYCL (GPU).
VERSION=4.5.0; GIT=https://github.com/RenderKit/embree.git; REF=v4.5.0
DEPS="onetbb"
BUILDSYS=cmake
# EMBREE_IGNORE_CMAKE_CXX_FLAGS=OFF: keep the QNX toolchain's flags.
CMAKE_ARGS_EXTRA=( -DEMBREE_TUTORIALS=OFF -DEMBREE_ISPC_SUPPORT=OFF -DEMBREE_SYCL_SUPPORT=OFF
                   -DEMBREE_STATIC_LIB=OFF -DEMBREE_ZIP_MODE=OFF -DEMBREE_TASKING_SYSTEM=TBB
                   -DEMBREE_IGNORE_CMAKE_CXX_FLAGS=OFF -DEMBREE_TESTING_INTENSITY=0 )
[ "$QNX_ARCH" = x86_64 ] && CMAKE_ARGS_EXTRA+=( -DEMBREE_MAX_ISA=AVX2 )
[ "$QNX_ARCH" = aarch64le ] && CMAKE_ARGS_EXTRA+=( -DEMBREE_MAX_ISA=NEON )
:
