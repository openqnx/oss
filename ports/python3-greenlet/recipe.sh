# greenlet: lightweight coroutines switched explicitly inside one thread
# (greenlet.greenlet, switch/throw, parent chains, getcurrent, settrace,
# contextvars per greenlet). Each greenlet has its own slice of the C
# stack, saved and restored by a few lines of assembly per architecture
# (src/greenlet/platform: switch_amd64_unix.h and switch_aarch64_gcc.h,
# selected by compiler and CPU, not by operating system). SQLAlchemy's
# asyncio extension runs its synchronous core in one (greenlet_spawn);
# gevent and eventlet are built on it. A setuptools C++ extension
# (greenlet._greenlet), cross compiled like msgpack (scripts/lib/pywheel.sh).
# setup.py also builds the two small extensions of greenlet.tests, which
# upstream's wheels carry with the package's own test suite.
VERSION=3.5.6
TARBALL=https://files.pythonhosted.org/packages/3e/6e/0091f175ccd02b02bc8811bbcbcc6ac2e980be116e3b2f7a736ca322bf84/greenlet-3.5.6.tar.gz
SHA256=8e67c43bdfc88d5fee6db0d3e40175b362fc95fb85f0412d233b9b203c53a575
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/headers (greenlet.h, the C API for other extensions) goes
# where pip puts it: $PREFIX/include/python3.14/greenlet/.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77.0.3"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
do_install() { qnx_py_install && qnx_py_install_data; }
