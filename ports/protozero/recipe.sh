# protozero: header-only C++ library to read and write protocol buffer data without code
# generation.
VERSION=1.8.2; GIT=https://github.com/mapbox/protozero.git; REF=v1.8.2
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
