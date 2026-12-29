# frozenlist: FrozenList, a list that can be frozen (made immutable and
# hashable) once it is filled; aiohttp and aiosignal keep their handler
# lists in it. Built with its extension (frozenlist._frozenlist, Cython,
# compiled as C++ for std::atomic); the pure-Python class stays in the
# package (FROZENLIST_NO_EXTENSIONS=1 selects it at run time).
# The package's own PEP 517 backend (packaging/pep517_backend) runs Cython
# on the build machine (the venv's) and compiles the result with the
# compiler of the environment, so the extension is cross compiled like the
# setuptools ones (scripts/lib/pywheel.sh). By default it does that in a
# copy of the source in a temporary directory with a random name, which the
# generated file records (__FILE__): with its "build-inplace" setting it
# compiles where it is, here a copy of the source at a fixed place in the
# build tree (the source tree is shared by both architectures).
# Patch 0001 gives this release's backend that setting.
VERSION=1.8.0
TARBALL=https://files.pythonhosted.org/packages/2d/f5/c831fac6cc817d26fd54c7eaccd04ef7e0288806943f7cc5bbf69f3ac1f0/frozenlist-1.8.0.tar.gz
SHA256=3ede829ed8d842f6cd48fc7081d7a41001a56f1f38603f9d49bf3020d59a31ad
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# expandvars: imported by the backend; Cython: what it asks for when it
# builds the extension (get_requires_for_build_wheel).
do_configure() { qnx_py_venv "setuptools>=77" "expandvars" "Cython>=3.1.1"; }
do_build() {
  rm -rf "$B/src" && cp -a "$S" "$B/src" || return 1
  S="$B/src" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel -Cbuild-inplace=true
}
do_install() { qnx_py_install; }
