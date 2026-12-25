# regex: an alternative regular expression module, a superset of the
# standard re: fuzzy matching, Unicode properties and scripts (\p{...}),
# overlapped matches, nested sets, variable-length lookbehind. Its matcher
# regex._regex is a setuptools C extension (two C files, no dependencies),
# cross compiled like netifaces (scripts/lib/pywheel.sh).
VERSION=2026.12.19
TARBALL=https://files.pythonhosted.org/packages/d9/ba/c90ca0c8ab62bd547a9d200c2402c19147c2247f5deb4e21701474398be0/regex-2026.12.19.tar.gz
SHA256=a37cc60c211acc3964e62acea22188636f90c6d4a017e0b1adf171219f7ae724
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
