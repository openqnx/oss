# grpcio (module grpc): gRPC for Python -- channels, stubs, servers and
# the asyncio API (grpc.aio) on top of gRPC core, through the Cython
# extension grpc._cython.cygrpc.
# The extension compiles gRPC core from this source distribution (the
# release has no option to link an installed libgrpc: the module uses
# core's internal headers), so the QNX changes of the grpc port are
# repeated here as patches 0001 and 0002. What core depends on is taken
# from the ported libraries instead of the bundled copies: OpenSSL, zlib,
# c-ares, RE2 and abseil (GRPC_PYTHON_BUILD_SYSTEM_*); upb, utf8_range,
# xxhash and address_sorting stay bundled and are hidden in the module (the
# version script exports PyInit_cygrpc only).
#  - GRPC_PYTHON_BUILD_SYSTEM_PREFIX (patch 0003): the system libraries are
#    in the stage, not in the build machine's /usr.
#  - setup.py looks at the platform Python runs on, which in this cross
#    build is the build machine: GRPC_PYTHON_CFLAGS/LDFLAGS replace the
#    flags it would pick for that (-static-libgcc, -lpthread). libsocket
#    is added: the socket calls are not in libc on QNX.
#  - -std=gnu++17 is on CXXFLAGS only (C sources are compiled too), the
#    standard abseil and the grpc port were built with.
#  - --as-needed: setup.py links every libabsl_*.so it finds.
#  - The Cython output (cygrpc.cpp) is part of the source distribution and
#    is used as it is, so Cython is not installed (--skip-dependency-check:
#    pyproject.toml lists it for builds from git).
VERSION=1.86.1
TARBALL=https://files.pythonhosted.org/packages/2a/74/da73092a5af63c4b799df7c4062f6523b1a0a934fccdede1cbc2c0445a31/grpcio-1.86.1.tar.gz
SHA256=46458eb6eb1e12552f14fd6ef2d69cab1829828072553d41feb0ba4ec0128ce8
DEPS="python3 python3-typing-extensions zlib openssl c-ares re2 abseil"
RUNTIME_DEPS="python3 python3-typing-extensions zlib openssl c-ares re2 abseil"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77.0.1"; }
do_build() {
  rm -rf "$S/build" "$S/pyb"   # setuptools' build tree is in the source: no stale objects
  local f="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS"
  GRPC_PYTHON_BUILD_SYSTEM_OPENSSL=1 GRPC_PYTHON_BUILD_SYSTEM_ZLIB=1 GRPC_PYTHON_BUILD_SYSTEM_CARES=1 \
  GRPC_PYTHON_BUILD_SYSTEM_RE2=1 GRPC_PYTHON_BUILD_SYSTEM_ABSL=1 \
  GRPC_PYTHON_BUILD_SYSTEM_PREFIX="$STAGE$PREFIX" \
  GRPC_PYTHON_BUILD_WITH_CYTHON=0 GRPC_PYTHON_BUILD_EXT_COMPILER_JOBS="$(nproc)" \
  GRPC_PYTHON_CFLAGS="-fvisibility=hidden -fno-wrapv -fno-exceptions" \
  GRPC_PYTHON_LDFLAGS="-Wl,--version-script=$S/src/python/grpcio/cygrpc_exports.lds -lsocket" \
  CFLAGS="$f" CXXFLAGS="-std=gnu++17 $f" LDFLAGS="-L$STAGE$PREFIX/lib -Wl,--as-needed" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel --skip-dependency-check
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/grpc/_cython/"cygrpc*.so >/dev/null
}
