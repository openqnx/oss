# g2o: general framework for graph optimization (SLAM, bundle adjustment). Ported by request; see ports/g2o/README.md.
# SSE autodetection is off: it probes the build machine's CPU, not the target's.
# Tests are not built (they need the source tree at run time).
VERSION=20241228_git; GIT=https://github.com/RainerKuemmerle/g2o.git; REF=20241228_git
# Eigen (headers) for all matrix work; SuiteSparse (CHOLMOD, CSparse) and OpenBLAS/METIS behind
# it for the sparse solvers; spdlog (with fmt) for logging.
DEPS="eigen fmt spdlog suitesparse openblas metis"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DG2O_BUILD_UNITTESTS=OFF -DDO_SSE_AUTODETECT=OFF )
