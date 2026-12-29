# ifaddr: the network interfaces of the machine and their IPv4/IPv6
# addresses (ifaddr.get_adapters()), through getifaddrs() called with ctypes.
# zeroconf uses it to choose the interfaces it announces on. Pure Python,
# built from the source distribution because it needs a QNX patch (libsocket,
# BSD socket address layout). 0.2.0 (2022) is the newest release.
VERSION=0.2.0
TARBALL=https://files.pythonhosted.org/packages/e8/ac/fb4c578f4a3256561548cd825646680edcadb9440f3f68add95ade1eb791/ifaddr-0.2.0.tar.gz
SHA256=cc0cbfcaabf765d44595825fb96a99bb12c79716b73b44330ea38ee2b0c4aed4
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
