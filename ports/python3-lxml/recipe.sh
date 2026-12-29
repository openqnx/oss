# lxml: the ElementTree API on libxml2 and libxslt (XML/HTML parsing,
# XPath, XSLT, XML Schema/RelaxNG validation, lxml.objectify). A setuptools
# C extension, cross compiled like Pillow (scripts/lib/pywheel.sh), against
# the ported libxml2, libxslt and libexslt (dynamically linked, found with
# pkg-config in staging). The source distribution carries the C files
# Cython generated; the build still asks for Cython (pyproject.toml), which
# the build venv provides.
VERSION=6.2.1
TARBALL=https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz
SHA256=6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6
DEPS="python3 libxml2 libxslt zlib"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77" "Cython>=3.3.2,<3.4"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  qnx_py_wheel
}
do_install() { qnx_py_install; }
