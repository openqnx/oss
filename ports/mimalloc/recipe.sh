# mimalloc: Microsoft's compact general-purpose allocator (link it, or preload
# it to replace malloc), with QNX's changes (patches/0001, from
# github.com/qnx-ports/mimalloc).
VERSION=3.7.2; GIT=https://github.com/microsoft/mimalloc.git; REF=v3.7.2
DEPS=""
BUILDSYS=cmake
# check_big_endian() runs a program, which cannot be done when cross-compiling:
# both targets are little endian, where that program exits with 1.
CMAKE_ARGS_EXTRA=( -DMI_BUILD_TESTS=OFF -DMI_BUILD_OBJECT=OFF -DMI_OVERRIDE=OFF -DMI_BIG_ENDIAN_EXITCODE=1 )
