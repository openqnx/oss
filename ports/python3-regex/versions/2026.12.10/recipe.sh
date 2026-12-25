# regex: an alternative regular expression module, a superset of the
# standard re: fuzzy matching, Unicode properties and scripts (\p{...}),
# overlapped matches, nested sets, variable-length lookbehind. Its matcher
# regex._regex is a setuptools C extension (two C files, no dependencies),
# cross compiled like netifaces (scripts/lib/pywheel.sh).
VERSION=2026.12.10
TARBALL=https://files.pythonhosted.org/packages/d0/26/2cd27250d7c1734919a02a3a4db7212e4ea3615ccf24109d9f5bc4258692/regex-2026.12.10.tar.gz
SHA256=85c33bab61df950b78b0084d72bd1ef636da68aaab453bd7a9852d3cbdb98c0f
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=78"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  qnx_py_wheel
}
do_install() { qnx_py_install; }
