# pycups: Python bindings for libcups ("import cups") -- cups.Connection
# (printers, classes, jobs, printing files, queue administration, server
# settings, PPD access), cups.PPD, cups.IPPRequest and the CUPS constants.
# What system-config-printer and other Python printing tools are written on.
# A setuptools C extension, cross compiled against the ported CUPS
# (scripts/lib/pywheel.sh).
VERSION=2.0.4
TARBALL=https://files.pythonhosted.org/packages/96/c4/b077f0422cd031e4f3a47c75ce0bcf77f2f2e5bf3648f6945a4d09fd44a5/pycups-2.0.4.tar.gz
SHA256=843e385c1dbf694996ca84ef02a7f30c28376035588f5fbeacd6bae005cf7c8d
# libiconv: PPD strings are converted with iconv() (patches/0001).
DEPS="python3 cups libiconv"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# setup.py imports distutils, which Python 3.12 dropped: setuptools carries it.
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
