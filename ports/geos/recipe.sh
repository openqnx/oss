# geos: geometry engine: the C++ port of JTS (intersections, buffers, unions, validity)
# with a C API.
VERSION=3.15.1; GIT=https://github.com/libgeos/geos.git; REF=3.15.1
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
