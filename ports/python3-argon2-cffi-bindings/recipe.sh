# argon2-cffi-bindings (module _argon2_cffi_bindings): the C side of
# argon2-cffi -- the Argon2 reference library (bundled in the source
# distribution: the optimised SSE2 code on x86_64, the portable code on
# aarch64le) and its CFFI module, whose C source is checked into the
# release. Built for the QNX target by scikit-build-core, as ml_dtypes is
# (scripts/lib/pywheel.sh); the module uses the stable ABI (_ffi.abi3.so)
# and needs cffi's _cffi_backend at run time.
VERSION=26.2.0
TARBALL=https://files.pythonhosted.org/packages/76/3b/f7bd1daac24c7017b6d09d05c56bb3f71aaae76b2ac4234ed2c00e0dd2d2/argon2_cffi_bindings-26.2.0.tar.gz
SHA256=f21ab89bb9850f32b9ca038d9961424bb0d3669d579cbbbfed068cffa6fc0643
DEPS="python3 python3-cffi"
RUNTIME_DEPS="python3 python3-cffi"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# setuptools-scm reads the version from the sdist's PKG-INFO.
do_configure() { qnx_py_venv "scikit-build-core>=1.0" "setuptools-scm>=8"; }
# CMake is pointed at the QNX toolchain and the target's Python headers.
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/_argon2_cffi_bindings/"_ffi*.so >/dev/null
}
