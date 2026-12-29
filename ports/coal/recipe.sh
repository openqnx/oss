# Coal (the successor of hpp-fcl, itself a fork of FCL): collision detection
# and distance computation between geometric shapes -- boxes, spheres,
# capsules, cylinders, cones, ellipsoids, convex polytopes, half spaces,
# planes, triangle meshes in bounding volume hierarchies, height fields and
# octrees -- with GJK/EPA, contact patches, broad-phase managers and
# serialization. Pinocchio's collision support and motion planners build on
# it.
#
# Built: libcoal with the headers, the CMake package and coal.pc.
# With: OctoMap octrees (found when ports/octomap is staged), Qhull convex
# hulls (ConvexBase::convexHull; libqhull_r, with Qhull's C++ classes linked
# in statically), mesh loading through Assimp.
# Left out: the Python bindings (need eigenpy and a target Python build of
# Boost.Python), the hpp-fcl compatibility headers
# (COAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL), logging through Boost.Log,
# the documentation and the tests.
# The jrl-cmakemodules build scripts are the "cmake" git submodule, cloned
# with the source.
VERSION=3.0.4; GIT=https://github.com/coal-library/coal.git; REF=v3.0.4
DEPS="eigen boost assimp octomap qhull zlib"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_PYTHON_INTERFACE=OFF
                   -DCOAL_HAS_QHULL=ON
                   -DCOAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL=OFF
                   -DCOAL_ENABLE_LOGGING=OFF
                   -DINSTALL_DOCUMENTATION=OFF -DBUILD_DOCUMENTATION=OFF )
