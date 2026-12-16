# faiss: Meta's library for similarity search and clustering of dense
# vectors -- exact (IndexFlat), inverted-file (IVF), product/scalar
# quantisation (PQ, SQ), graph (HNSW, NSG) and binary indexes, k-means,
# PCA, index I/O and the index_factory strings. CPU only (no CUDA/ROCm,
# no Metal), C++ library libfaiss.so.1.16 (patches/0001 gives it its soname).
# The Python binding (SWIG) is not built here.
#
# BLAS and LAPACK (sgemm_, ssyrk_, sgesvd_, ssyev_, sgeqrf_) come from the
# openblas component, whose LAPACK is its C translation; named directly, as
# FindBLAS would otherwise go looking for threaded OpenBLAS variants and
# MKL. OpenMP: the SDP's GCC has no libgomp, so the code is compiled with
# -fopenmp (GCC's GOMP_* calls) and linked against libomp of the openmp
# component, which implements them -- the flags and library are given to
# FindOpenMP, whose own probe would link with -fopenmp and ask for libgomp.
#
# SIMD: on x86_64 one library with runtime dispatch (FAISS_OPT_LEVEL=dd:
# AVX2 and AVX-512 kernels compiled per file, chosen by CPUID at load
# time), so it runs on any x86_64 CPU; on aarch64 the NEON kernels, which
# faiss always compiles there (SVE detection needs getauxval, which only
# its Linux path has: on QNX it reports no SVE, so SVE is not built).
VERSION=1.16.1; GIT=https://github.com/facebookresearch/faiss.git; REF=v1.16.1
DEPS="openblas openmp"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  -DFAISS_ENABLE_GPU=OFF -DFAISS_ENABLE_CUVS=OFF -DFAISS_ENABLE_ROCM=OFF -DFAISS_ENABLE_METAL=OFF
  -DFAISS_ENABLE_MKL=OFF -DFAISS_ENABLE_SVS=OFF -DFAISS_ENABLE_DISK_IVF=OFF
  -DFAISS_ENABLE_PYTHON=OFF -DFAISS_ENABLE_C_API=OFF -DFAISS_ENABLE_EXTRAS=OFF
  -DFAISS_USE_LTO=OFF
  "-DFAISS_OPT_LEVEL=$([ "$QNX_ARCH" = x86_64 ] && echo dd || echo generic)"
  "-DBLAS_LIBRARIES=$STAGE$PREFIX/lib/libopenblas.so"
  "-DLAPACK_LIBRARIES=$STAGE$PREFIX/lib/libopenblas.so"
  -DOpenMP_CXX_FLAGS=-fopenmp -DOpenMP_CXX_LIB_NAMES=omp
  "-DOpenMP_omp_LIBRARY=$STAGE$PREFIX/lib/libomp.so"
)
