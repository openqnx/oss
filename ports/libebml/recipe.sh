# libEBML: a C++ library that reads and writes EBML (Extensible Binary Meta
# Language, RFC 8794), the binary markup Matroska is defined in. Under
# libMatroska and MKVToolNix.
VERSION=1.4.7; GIT=https://github.com/Matroska-Org/libebml.git; REF=release-1.4.7
# UTF-8 <-> UTF-16 for EBML Unicode strings is done with utfcpp (headers,
# build time only). The taglib component installs utfcpp (headers and CMake
# package) and is where it comes from here; without it staged, CMake would
# download a copy while configuring.
DEPS="taglib"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON )
