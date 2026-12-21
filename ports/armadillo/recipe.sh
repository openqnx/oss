# armadillo: C++ linear algebra library (matrices, decompositions, solvers,
# statistics) with a MATLAB-like API, on top of BLAS and LAPACK.
VERSION=15.8.1
TARBALL=https://downloads.sourceforge.net/arma/armadillo-15.8.1.tar.xz
SHA256=16f3248cb9c6479ee99e0e7e8e50a1b2f9597b1a0a7190861a7552b8516263a2
# BLAS and LAPACK both come from OpenBLAS, which is built with its LAPACK
# (C_LAPACK): OPENBLAS_PROVIDES_LAPACK makes the libarmadillo wrapper link
# libopenblas only. Without it CMake also picked up clapack's reference
# liblapack/libblas from staging, whose libf2c needs a Fortran MAIN__.
# ARPACK and SuperLU (sparse eigen/solvers) are not ported: not used.
DEPS="openblas"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DOPENBLAS_PROVIDES_LAPACK=ON -DALLOW_FLEXIBLAS_LINUX=OFF -DBUILD_SMOKE_TEST=OFF )
