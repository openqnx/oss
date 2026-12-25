# kleidiai: Arm's micro-kernels for AI workloads (matrix multiplication with
# quantized and floating-point operands, packing routines) in C and assembly,
# the kernels that frameworks such as XNNPACK, LiteRT and llama.cpp call on
# Arm CPUs. Ported by request; see ports/kleidiai/README.md.
# Arm only (its kernels are AArch64 NEON/SVE/SME code), so aarch64le only.
# Upstream's unit tests are left out: their CPU-feature check reads Linux's
# getauxval/hwcaps and has no QNX branch; tests/src/test_kleidiai.c checks a
# NEON kernel against a plain C reference instead.
VERSION=1.35.0; GIT=https://github.com/ARM-software/kleidiai.git; REF=v1.35.0
DEPS=""
BUILDSYS=cmake
ARCHES_SUPPORTED="aarch64le"
CMAKE_ARGS_EXTRA=( -DKLEIDIAI_BUILD_TESTS=OFF -DKLEIDIAI_BUILD_BENCHMARK=OFF -DBUILD_SHARED_LIBS=ON )
