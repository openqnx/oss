# python-lz4: LZ4 compression for Python -- lz4.frame (the interoperable
# frame format: one-shot, streaming, file objects) and lz4.block (the
# experimental lz4.stream module is not built, as upstream's default). C
# extension modules, cross compiled like python-zstandard
# (scripts/lib/pywheel.sh). setup.py asks pkg-config for liblz4 and links
# the ported lz4 library instead of compiling the copy bundled in the
# sdist (lz4libs/); the build stops if that did not happen.
VERSION=4.4.5
TARBALL=https://files.pythonhosted.org/packages/57/51/f1b86d93029f418033dddf9b9f79c8d2641e7454080478ee2aab5123173e/lz4-4.4.5.tar.gz
SHA256=5f0b9e53c1e82e88c10d7c180069363980136b9d7a8306c4dca4f760d60c39f0
DEPS="python3 lz4"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# setuptools_scm and pkgconfig: named in pyproject.toml's build
# requirements (the version comes from the sdist's PKG-INFO).
do_configure() { qnx_py_venv "setuptools>=77" "setuptools_scm[toml]>=6.2" "pkgconfig"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  PYLZ4_USE_SYSTEM_LZ4=1 qnx_py_wheel || return 1
  # The bundled sources are only compiled when pkg-config did not find
  # liblz4: their objects would be in the build tree.
  if find "$S/build" -path '*lz4libs*' -name '*.o' | grep -q .; then
    echo "the bundled lz4 was compiled instead of the system library"; return 1
  fi
}
do_install() { qnx_py_install; }
