# anyio: structured concurrency (task groups, cancel scopes, streams,
# worker threads) on asyncio. The trio backend is an optional extra and is
# not required.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.17.0
TARBALL=https://files.pythonhosted.org/packages/7f/91/e3093099b1b5fc519da2d0a3c08068408f0e9693481ae7bce5ccfd444280/anyio-4.17.0-py3-none-any.whl
SHA256=211f4001d0faeb9c51acbb0555f063aa074a1b19f93ae577af258c1a4b6db765
DEPS="python3 python3-idna python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-idna python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
