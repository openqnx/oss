# libMatroska: a C++ library that reads and writes Matroska (MKV, MKA,
# WebM) files on top of libEBML -- the element classes of the Matroska
# specification (segments, clusters, tracks, cues, chapters, tags).
# MKVToolNix is built on it.
VERSION=1.7.2; GIT=https://github.com/Matroska-Org/libmatroska.git; REF=release-1.7.2
DEPS="libebml"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_EXAMPLES=OFF )
