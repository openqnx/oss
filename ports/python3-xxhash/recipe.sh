# python-xxhash: the xxHash family (XXH32, XXH64, XXH3 64/128 bit) with a
# hashlib-like interface. A setuptools C extension, cross compiled like
# netifaces (scripts/lib/pywheel.sh). XXHASH_LINK_SO makes setup.py link
# the ported libxxhash instead of compiling the copy bundled in the source
# distribution (deps/xxhash, the same 0.8.4); the x86 run-time dispatch
# variant is then not used, as a shared libxxhash does not export it.
VERSION=4.1.0
TARBALL=https://files.pythonhosted.org/packages/c9/b5/3d11d3830ace56d67ea83136c24385c3b07da5a9bc62b73b0b94ac096da3/xxhash-4.1.0.tar.gz
SHA256=c9b288e4c1f5dae54417bc8a05e6f6daf505783d916b4783f4dd2f2e7d5db486
DEPS="python3 xxhash"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  XXHASH_LINK_SO=1 \
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
