# yarl: URL, an immutable URL class -- parsing and building, the parts
# (scheme, user, host, port, path, query as a MultiDict, fragment), IDNA
# hosts, percent-encoding kept canonical, joining and relative references,
# with_*/update_query/extend_query. aiohttp's URL type. Built with its
# extension (yarl._quoting_c, Cython: the quoter and unquoter); the
# pure-Python quoting stays in the package (YARL_NO_EXTENSIONS=1 selects it
# at run time).
# The package's own PEP 517 backend (packaging/pep517_backend) runs Cython
# on the build machine (the venv's) and compiles the result with the
# compiler of the environment, so the extension is cross compiled like the
# setuptools ones (scripts/lib/pywheel.sh). By default it does that in a
# copy of the source in a temporary directory with a random name, which the
# generated file records (__FILE__): with its "build-inplace" setting it
# compiles where it is, here a copy of the source at a fixed place in the
# build tree (the source tree is shared by both architectures).
VERSION=1.25.1
TARBALL=https://files.pythonhosted.org/packages/75/16/e8be8e2fb175bbf41a0680381a319f1199fae256588241a2ac8677eafb49/yarl-1.25.1.tar.gz
SHA256=03dd38de09bc213e9a8b29761eec33ee1d5318dac0e49d8af36e4d27830e23a7
DEPS="python3 python3-idna python3-multidict python3-propcache"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: idna >= 2.0, multidict >= 4.0, propcache >= 0.2.1).
RUNTIME_DEPS="python3 python3-idna python3-multidict python3-propcache"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# expandvars: imported by the backend; Cython: what it asks for when it
# builds the extension (get_requires_for_build_wheel).
do_configure() { qnx_py_venv "setuptools>=77" "expandvars" "Cython>=3.1.2"; }
do_build() {
  rm -rf "$B/src" && cp -a "$S" "$B/src" || return 1
  S="$B/src" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" qnx_py_wheel -Cbuild-inplace=true
}
do_install() { qnx_py_install; }
