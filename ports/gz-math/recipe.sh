# gz-math: Gazebo's math library -- vectors, quaternions, poses, matrices,
# shapes and their inertia, PID controllers, splines, graphs, spherical
# coordinates -- plus the eigen3 component (conversions to Eigen types).
VERSION=9.3.0; GIT=https://github.com/gazebosim/gz-math.git; REF=gz-math9_9.3.0
DEPS="gz-cmake gz-utils eigen"
# No Ruby (SWIG) or Python (pybind11) bindings: the C++ library only.
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF -DSKIP_SWIG=ON -DSKIP_PYBIND11=ON )
