# anyio: structured concurrency (task groups, cancel scopes, streams,
# worker threads) on asyncio. The trio backend is an optional extra and is
# not required.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.16.0
TARBALL=https://files.pythonhosted.org/packages/a9/16/7757fb84c819accc7d7e9af5291b261e4abb8627ee040f99e7d35ef2457a/anyio-4.16.0-py3-none-any.whl
SHA256=c66ae634e0b8228396b801741beb3294326d4b6102f7bba4041c0dfb58c29026
DEPS="python3 python3-idna python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-idna python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
