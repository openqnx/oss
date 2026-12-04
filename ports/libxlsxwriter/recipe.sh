# libxlsxwriter: <what it is, in one line>. Ported by request; see ports/libxlsxwriter/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=1.2.5; GIT=https://github.com/jmcnamara/libxlsxwriter.git; REF=v1.2.5
# minizip (carried by libxlsxwriter) calls fopen64/fseeko64/ftello64, which QNX does not
# have: on 64-bit QNX off_t is 64 bits already, so the plain functions are used
# (IOAPI_NO_64). Without it the library builds, but linking a program to it fails.
DEPS="zlib"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DIOAPI_NO_64=ON )
