# propcache: cached properties -- cached_property (per instance, in
# __dict__) and under_cached_property (in the object's _cache dict), the
# fast ones yarl and aiohttp use. Built with its extension
# (propcache._helpers_c, Cython); the pure-Python implementation stays in
# the package (PROPCACHE_NO_EXTENSIONS=1 selects it at run time).
# The package's own PEP 517 backend (packaging/pep517_backend) runs Cython
# on the build machine (the venv's) and compiles the result with the
# compiler of the environment, so the extension is cross compiled like the
# setuptools ones (scripts/lib/pywheel.sh). By default it does that in a
# copy of the source in a temporary directory with a random name, which the
# generated file records (__FILE__): with its "build-inplace" setting it
# compiles where it is, here a copy of the source at a fixed place in the
# build tree (the source tree is shared by both architectures).
VERSION=0.5.4
TARBALL=https://files.pythonhosted.org/packages/b3/9a/9fbf4e4ec0c2d7f1c32519fff782ef467859b8faa9fbc5331a96f6395d43/propcache-0.5.4.tar.gz
SHA256=ff6b113f50bc066a698db5d944d2c6dc7507168dd3341e255a8892fd0715a558
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# expandvars: imported by the backend; Cython: what it asks for when it
# builds the extension (get_requires_for_build_wheel).
do_configure() { qnx_py_venv "setuptools>=77" "expandvars" "Cython>=3.2.0"; }
do_build() {
  rm -rf "$B/src" && cp -a "$S" "$B/src" || return 1
  S="$B/src" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" qnx_py_wheel -Cbuild-inplace=true
}
do_install() { qnx_py_install; }
