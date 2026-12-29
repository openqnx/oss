# regex: an alternative regular expression module, a superset of the
# standard re: fuzzy matching, Unicode properties and scripts (\p{...}),
# overlapped matches, nested sets, variable-length lookbehind. Its matcher
# regex._regex is a setuptools C extension (two C files, no dependencies),
# cross compiled like netifaces (scripts/lib/pywheel.sh).
VERSION=2026.12.23
TARBALL=https://files.pythonhosted.org/packages/07/c4/4f9c38260e34c1c27d95a58e3a9df2e8a5718aa97a9d909e9bedcb134219/regex-2026.12.23.tar.gz
SHA256=eb23d2a9bb8380da2fd1020325c225f4d1131e748e965fce793b84b6b002fbbd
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
