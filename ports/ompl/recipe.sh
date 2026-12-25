# OMPL, the Open Motion Planning Library: sampling-based motion planners (RRT,
# RRT*, PRM, KPIECE, BIT*, ...) over state spaces such as SE(2), SE(3) and
# real vector spaces. MoveIt 2 plans with it (moveit_planners_ompl).
# The C++ library only: the Python bindings (nanobind, new in 2.0), the VAMP
# backend (a git submodule; SIMD collision checking for a fixed set of
# robots), demos and tests are not built. Python is not looked for at all:
# OMPL would otherwise add its nanobind copy to the build.
VERSION=2.0.3; GIT=https://github.com/ompl/ompl.git; REF=2.0.3
DEPS="boost eigen"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DOMPL_BUILD_PYTHON_BINDINGS=OFF -DOMPL_BUILD_VAMP=OFF -DOMPL_BUILD_DEMOS=OFF -DOMPL_BUILD_TESTS=OFF
                   -DCMAKE_DISABLE_FIND_PACKAGE_Python=ON -DCMAKE_DISABLE_FIND_PACKAGE_spot=ON
                   -DCMAKE_DISABLE_FIND_PACKAGE_Triangle=ON -DCMAKE_DISABLE_FIND_PACKAGE_flann=ON
                   -DCMAKE_DISABLE_FIND_PACKAGE_yaml-cpp=ON -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON )
