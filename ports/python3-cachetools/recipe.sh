# cachetools: memoizing collections and decorators -- LRU, LFU, FIFO, RR,
# TTL and TLRU caches, @cached and @cachedmethod.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=8.0.5
TARBALL=https://files.pythonhosted.org/packages/57/5b/ccd719f903d8b6afef153162b51d90fb39fd3fa839203f717b61b6bf1594/cachetools-8.0.5-py3-none-any.whl
SHA256=bfde872a3964b249d4d8ff61a426010e44b2fa95c1984685831f84ceb678dca6
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
