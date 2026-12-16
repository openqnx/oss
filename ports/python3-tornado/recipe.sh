# tornado: web framework and asynchronous networking (HTTP server and client, IOLoop, websockets).
# Pure Python, published as a source distribution only: built into a
# platform-independent wheel here (see scripts/lib/pywheel.sh).
VERSION=6.6.2
TARBALL=https://files.pythonhosted.org/packages/d9/6b/2d39e2981c79955ae24297126a381653932c737d67fb9344759798a1fe50/tornado-6.6.2.tar.gz
SHA256=1e33a35c0c4add27f741305ba03a8730db5d15d2198c7bb85101843822bd1595
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# Its C speed-ups (tornado.speedups) are optional: the pure-Python ones are used.
do_build() { TORNADO_EXTENSION=0 qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
