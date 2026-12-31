# ncnn: Tencent's neural-network inference framework, tuned for CPUs (x86 SSE/AVX,
# Arm NEON), with a Vulkan compute path for GPUs, as a shared library. Its
# threads are OpenMP's (Option::num_threads, by default one per CPU), here with
# LLVM's libomp, the openmp component: QNX's GCC has no OpenMP runtime of its
# own (patch 0002). Programs that link libncnn need neither -fopenmp nor libomp.
VERSION=20261020; GIT=https://github.com/Tencent/ncnn.git; REF=20261020
DEPS="openmp"
BUILDSYS=cmake
# Vulkan: the SDP has the loader (libvulkan.so.1), the drivers come with a
# board's graphics packages; a virtual machine or a board without one has no
# loader, and libncnn still has to load there. ncnn's own answer is its
# default: NCNN_SIMPLEVK, a loader of its own with its own copy of the Vulkan
# declarations. libncnn does not link libvulkan (and the build does not look
# for it): it opens libvulkan.so, then libvulkan.so.1, when a program first
# asks for a GPU (ncnn::get_gpu_count(), Option::use_vulkan_compute, which is
# off unless a program sets it; benchncnn's fourth argument), and reports no
# GPU when there is none -- the network then runs on the CPU.
# On a board the SDP's Vulkan loader needs QNX Screen running: without it the
# SDP's libraries end the process that opens a Vulkan device.
# The layers' compute shaders are kept as GLSL text in the library and
# compiled when a pipeline is created, by the glslang that ncnn pins as a
# submodule (cloned with the source), built into libncnn with hidden symbols:
# not the glslang component, whose shared libraries every user of libncnn
# would then need. Patch 0001 keeps that copy's symbols out of libncnn's
# exports, so it cannot be mixed up with the component's libglslang.so in a
# process that loads both.
# NCNN_VERSION: upstream puts the date of the build there, and in the file name of
# the library, when it is not given.
CMAKE_ARGS_EXTRA=( -DNCNN_VERSION="$VERSION" -DNCNN_SHARED_LIB=ON -DNCNN_VULKAN=ON -DNCNN_SIMPLEVK=ON -DNCNN_SYSTEM_GLSLANG=OFF
                   -DNCNN_OPENMP=ON -DNCNN_BUILD_TOOLS=OFF -DNCNN_BUILD_EXAMPLES=OFF -DNCNN_BUILD_BENCHMARK=ON -DNCNN_BUILD_TESTS=OFF -DNCNN_PYTHON=OFF -DNCNN_SIMPLEOCV=ON )
# The licences: ncnn's own and that of the glslang built into the library.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local l="$STAGE$PREFIX/share/licenses/ncnn"
  install -Dm644 "$S/LICENSE.txt" "$l/LICENSE.txt" && install -m644 "$S/glslang/LICENSE.txt" "$l/LICENSE.glslang" || return 1
}
