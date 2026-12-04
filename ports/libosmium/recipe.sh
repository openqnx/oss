# libosmium: <what it is, in one line>. Ported by request; see ports/libosmium/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=2.23.1; GIT=https://github.com/osmcode/libosmium.git; REF=v2.23.1
# Header-only: the examples, unit tests and per-header compile checks (which want GDAL,
# GEOS, PROJ and more) are not built; a program that uses libosmium links what it reads.
DEPS="protozero expat zlib bzip2 lz4 boost"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DBUILD_EXAMPLES=OFF -DBUILD_HEADERS=OFF -DBUILD_BENCHMARKS=OFF -DBUILD_DATA_TESTS=OFF )
