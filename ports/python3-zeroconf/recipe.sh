# zeroconf: multicast DNS service discovery (mDNS/DNS-SD, RFC 6762/6763) in
# Python -- register services, browse for them, resolve names; synchronous
# (Zeroconf, ServiceBrowser) and asyncio (AsyncZeroconf) interfaces. The
# daemon counterpart is ports/avahi; this one needs no daemon.
# Built with its optional Cython extensions (the packet parser, cache and
# handlers: 18 modules), generated on the build machine and cross compiled
# like msgpack's (scripts/lib/pywheel.sh); the same modules stay in the
# package as Python sources.
# The build script falls back to a pure-Python package without a word when
# an extension does not compile: REQUIRE_CYTHON makes a missing Cython an
# error, and the build checks that the wheel holds the 18 modules.
VERSION=0.154.1
TARBALL=https://files.pythonhosted.org/packages/66/84/bfbf32f777495ff9d96aff380570cd1b38e05f8787c0d6d4cc6a144c2033/zeroconf-0.154.1.tar.gz
SHA256=2fca3578ef75cbb4d623b35679849b7dfbb2ed956910153039354d297e1910b9
DEPS="python3 python3-ifaddr"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-ifaddr"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77.0" "Cython>=3.0.8" "poetry-core>=2.1.0"; }
do_build() {
  rm -rf "$S/build"
  REQUIRE_CYTHON=1 CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" qnx_py_wheel || return 1
  local n; n=$("$WS/hosttools/bin/python$QNX_PYV" -m zipfile -l "$B"/wheel/*.whl | grep -c '\.so')
  [ "$n" -eq 18 ] || { echo "zeroconf: $n of 18 extension modules in the wheel"; return 1; }
}
do_install() { qnx_py_install; }
