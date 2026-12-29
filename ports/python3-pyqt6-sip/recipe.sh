# PyQt6-sip: the sip extension module of PyQt6 (PyQt6.sip) -- the C run-time
# every PyQt6 binding module is built on (object ownership, type
# conversion, wrapping). It is released separately from PyQt6 itself.
VERSION=13.13.2
TARBALL=https://files.pythonhosted.org/packages/b3/7d/a0793b5d2c3554f2b746c8d48af9eefe8fcb97ed5f6c77f9aa66073eb601/pyqt6_sip-13.13.2.tar.gz
SHA256=a71f0dee08c8a89399bb7c1573de04a54a8c72eeef14cc21385b8a3c11976efa
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  # -DNDEBUG and the prefix maps: the assert()s in Python's inline header
  # functions would put the build's header paths in the module.
  CFLAGS="-O2 -DNDEBUG -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
