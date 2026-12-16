# caio: asynchronous file I/O for asyncio. Its C backends are Linux's
# (linux_aio, io_uring) and a thread-pool one; the pure Python wheel
# installed here has the python_aio backend (a thread pool, pure Python),
# which is what caio selects when no compiled backend is present, so it is
# platform independent.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.12.10
TARBALL=https://files.pythonhosted.org/packages/5c/c3/1c44005ec4d4c3f7c51b707308efe7836ee16c466f4ff2e2a6f2089eceee/caio-0.12.10-py3-none-any.whl
SHA256=b34a5483b987d207348ebbf86921bc42f08abcde833b91e0caa8760c7daa2f03
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
