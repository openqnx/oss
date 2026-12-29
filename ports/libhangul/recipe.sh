# libhangul: Hangul input (keyboard automata) and Hanja lookup library.
# The patch makes loading the Hanja table quick on QNX (seconds before).
VERSION=0.2.0; GIT=https://github.com/libhangul/libhangul.git; REF=libhangul-0.2.0
# iconv is not in QNX's C library: libhangul converts with the ported libiconv, which has
# to be named at link time (the build does not look for it).
DEPS="libiconv"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DCMAKE_SHARED_LINKER_FLAGS=-liconv -DCMAKE_EXE_LINKER_FLAGS=-liconv )
