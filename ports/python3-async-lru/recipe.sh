# async-lru: an LRU cache decorator for asyncio coroutines (alru_cache),
# with TTL and cache_info. Used by JupyterLab.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.5.0
TARBALL=https://files.pythonhosted.org/packages/75/13/077186b4ffdd4a2ef414a25b1e1a6cfd1a6ca850b419eb0ea3baae943ecf/async_lru-2.5.0-py3-none-any.whl
SHA256=2d14abccef499234ac89b36c2ef6e330c55ea0b923137c3d8181dd354116a9dc
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
