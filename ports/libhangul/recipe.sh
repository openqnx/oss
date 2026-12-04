# libhangul: <what it is, in one line>. Ported by request; see ports/libhangul/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=0.2.0; GIT=https://github.com/libhangul/libhangul.git; REF=libhangul-0.2.0
# iconv is not in QNX's C library: libhangul converts with the ported libiconv, which has
# to be named at link time (the build does not look for it).
DEPS="libiconv"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DCMAKE_SHARED_LINKER_FLAGS=-liconv -DCMAKE_EXE_LINKER_FLAGS=-liconv )
