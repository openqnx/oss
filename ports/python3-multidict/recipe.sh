# multidict: multi-valued mappings -- MultiDict and CIMultiDict (case
# insensitive keys), their read-only MultiDictProxy/CIMultiDictProxy views
# and istr -- as HTTP headers and URL query strings need them (aiohttp,
# yarl). Built with its C extension (multidict._multidict, plain C, no
# Cython), a setuptools C extension cross compiled like cffi
# (scripts/lib/pywheel.sh); the pure-Python implementation stays in the
# package (MULTIDICT_NO_EXTENSIONS=1 selects it at run time). setup.py also
# builds multidict._testcapi, the small module upstream's wheels carry for
# testing the C API capsule (multidict_capi.h).
VERSION=7.3.0
TARBALL=https://files.pythonhosted.org/packages/92/4d/3739e382b5af9b00f9a28e139931dcdb435e846627799766888ade5ffffa/multidict-7.3.0.tar.gz
SHA256=585b872616cf8b13fb406ade703174f8adc7787e947e2819ce7558cb6e56ae1c
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# No Cython in the venv: with it setup.py would add a third, test-only
# module (multidict._testcyapi) that no release wheel has.
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" qnx_py_wheel
}
do_install() { qnx_py_install; }
