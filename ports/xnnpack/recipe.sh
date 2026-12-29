VERSION=0-git-20260909; GIT=https://github.com/google/XNNPACK.git; COMMIT=d89ef6669a14db203b3b7935b1b3862cb63fb6df
# XNNPACK has no releases; pinned to the commit TensorFlow Lite 2.22.1 uses
# (ports/tensorflow-lite), with the cpuinfo and pthreadpool of the same pins.
DEPS="cpuinfo pthreadpool fxdiv"
CMAKE_ARGS_EXTRA=( -DXNNPACK_BUILD_TESTS=OFF -DXNNPACK_BUILD_BENCHMARKS=OFF -DXNNPACK_USE_SYSTEM_LIBS=ON
                   -DXNNPACK_LIBRARY_TYPE=shared -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DCPUINFO_SOURCE_DIR="$STAGE$PREFIX" -DPTHREADPOOL_SOURCE_DIR="$STAGE$PREFIX" -DFXDIV_SOURCE_DIR="$STAGE$PREFIX" -DXNNPACK_ENABLE_KLEIDIAI=OFF
                   # The SDP's compiler is GCC 12: it cannot build the kernels for these
                   # newest x86 extensions (upstream turns some off by itself, from the
                   # compiler version), nor Arm SME/SME2, which the cpuinfo QNX layer
                   # reports as absent.
                   -DXNNPACK_ENABLE_AVXVNNIINT8=OFF -DXNNPACK_ENABLE_AVX256VNNIGFNI=OFF
                   -DXNNPACK_ENABLE_AVX512AMX=OFF -DXNNPACK_ENABLE_AVX512FP16=OFF -DXNNPACK_ENABLE_AVX512BF16=OFF
                   -DXNNPACK_ENABLE_ARM_SME=OFF -DXNNPACK_ENABLE_ARM_SME2=OFF -DXNNPACK_BUILD_ALL_MICROKERNELS=OFF )
