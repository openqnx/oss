# cpp-httplib: HTTP/HTTPS client and server for C++, with WebSocket and
# server-sent events. Built as a shared library (HTTPLIB_COMPILE), as the Linux
# distributions do: the header is split into declarations and one compiled
# source, so programs compile quickly and share the TLS code. The soname
# carries the minor version: upstream changes the ABI with each 0.x.
# TLS (OpenSSL), gzip, Brotli and Zstandard are on; each is a public
# requirement of the httplib::httplib CMake target.
VERSION=0.73.0; GIT=https://github.com/yhirose/cpp-httplib.git; REF=v0.73.0
DEPS="openssl zlib brotli zstd"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DHTTPLIB_COMPILE=ON -DHTTPLIB_SHARED=ON
                   -DHTTPLIB_REQUIRE_OPENSSL=ON -DHTTPLIB_REQUIRE_ZLIB=ON
                   -DHTTPLIB_REQUIRE_BROTLI=ON -DHTTPLIB_REQUIRE_ZSTD=ON
                   -DHTTPLIB_TEST=OFF -DPython3_EXECUTABLE=/usr/bin/python3 )
# zstd's CMake package has zstd::libzstd stand for the static library when both
# are installed; the shared one keeps its symbols out of this library.
do_patch() { sed -i 's/:zstd::libzstd>/:zstd::libzstd_shared>/' "$SRCROOT/CMakeLists.txt" && grep -q 'zstd::libzstd_shared' "$SRCROOT/CMakeLists.txt"; }
