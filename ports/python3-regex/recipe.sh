# regex: an alternative regular expression module, a superset of the
# standard re: fuzzy matching, Unicode properties and scripts (\p{...}),
# overlapped matches, nested sets, variable-length lookbehind. Its matcher
# regex._regex is a setuptools C extension (two C files, no dependencies),
# cross compiled like netifaces (scripts/lib/pywheel.sh).
VERSION=2026.12.32
TARBALL=https://files.pythonhosted.org/packages/8a/28/dc7ff121ba8bd1735a0f812d084a2dc39fcb58c4b1b5ddb485b7c5b52a8a/regex-2026.12.32.tar.gz
SHA256=cfbc5e9c225da35b048d3db929e2ab554489b734e481310fe60df1b56b91ab86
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
