# python-zstandard: Zstandard compression for Python (one-shot, streaming,
# dictionaries). Its C backend, cross compiled like netifaces
# (scripts/lib/pywheel.sh), linked against the ported zstd library
# (--system-zstd) instead of the copy bundled in the sdist. The optional cffi
# backend is not built: the build's requirement check (cffi>=2 on the build
# machine) is skipped (-x), and without cffi setup.py leaves that backend out.
VERSION=0.26.0
TARBALL=https://files.pythonhosted.org/packages/a9/ba/74dc874b4da1f85dd007ab39aa8e3d740638c7f23b771241b91dc55fbff9/zstandard-0.26.0.tar.gz
SHA256=f8512a3ab00919f3a0352a02478b342bf33f6e71909a07e68a30a87b16c96471
DEPS="python3 zstd"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  qnx_py_wheel -x -C--build-option=--system-zstd
}
do_install() { qnx_py_install; }
