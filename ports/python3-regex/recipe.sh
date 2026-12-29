# regex: an alternative regular expression module, a superset of the
# standard re: fuzzy matching, Unicode properties and scripts (\p{...}),
# overlapped matches, nested sets, variable-length lookbehind. Its matcher
# regex._regex is a setuptools C extension (two C files, no dependencies),
# cross compiled like netifaces (scripts/lib/pywheel.sh).
VERSION=2026.12.30
TARBALL=https://files.pythonhosted.org/packages/d4/32/6003765a6c8e8200eb498262521ffef1b43e6bcf73ec62d4550298f6289f/regex-2026.12.30.tar.gz
SHA256=540657d7eb936d72d65213d4aaa92911dcb9d0ec400d650a3617eb6acd2def7f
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
