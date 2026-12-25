VERSION=5.0.1; GIT=https://gitlab.com/libeigen/eigen.git; REF=5.0.1
# Header-only install, as before. Built on its own, Eigen 5 also turns on its
# BLAS/LAPACK libraries and the demos; those are not part of this component.
# With nothing left to compile, configure no longer probes the C++ standard or
# the math library (the reason 3.4.0 needed EIGEN_TEST_CXX11).
#
# Two things a project that uses Eigen has to know about 5.x:
#  - find_package(Eigen3 <version>) accepts only what the request names:
#    "3.3" matches 3.3.x and "3" matches 3.x, so neither finds 5.0.1. A range
#    (3.3...5) or no version at all does.
#  - Eigen3Config.cmake defines only the Eigen3::Eigen target. The
#    EIGEN3_INCLUDE_DIR(S) / EIGEN3_FOUND variables of 3.x are gone.
CMAKE_ARGS_EXTRA=( -DEIGEN_BUILD_DOC=OFF -DEIGEN_BUILD_TESTING=OFF
                   -DEIGEN_BUILD_BLAS=OFF -DEIGEN_BUILD_LAPACK=OFF
                   -DEIGEN_BUILD_DEMOS=OFF
                   -DEIGEN_BUILD_PKGCONFIG=ON -DEIGEN_BUILD_CMAKE_PACKAGE=ON )
