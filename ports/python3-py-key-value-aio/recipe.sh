# py-key-value-aio: an async key-value store interface with backends
# (memory, disk directories through aiofile, and others with optional
# packages), TTLs, collections, pydantic adapters and wrappers
# (encryption with cryptography, compression, statistics). Used by FastMCP
# for caches and OAuth state; its filetree and memory extras (aiofile,
# anyio, cachetools) are dependencies of the fastmcp port.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.5.0
TARBALL=https://files.pythonhosted.org/packages/55/3e/1bf1b3cf3966304aec991bb6152e295493c77fad68a08694346d95290650/py_key_value_aio-0.5.0-py3-none-any.whl
SHA256=14268b72d1e2b94268c5b457a9bb065e9ee031c6617fa9c5adac795a776ccbfa
DEPS="python3 python3-beartype python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-beartype python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
