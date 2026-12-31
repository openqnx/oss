# httpx2: HTTP client with a sync and an async API, on httpcore2 -- the
# maintained continuation of httpx under a new import name (huggingface-hub
# and Starlette's test client use it; httpx stays installable next to it).
# The command line client (the "httpx2" script) needs the optional cli extra
# (click, pygments, rich) and is not installed; HTTP/2, SOCKS, WebSockets
# (wsproto) and the brotli/zstd decoders are optional extras as well.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.18.4
TARBALL=https://files.pythonhosted.org/packages/10/41/186d361f3384ed64a0c7c915e0568ecfbe98e63d6494f62a912b4038f572/httpx2-2.18.4-py3-none-any.whl
SHA256=4927c24567c854a0dc8b36fdfad0c112145d201b6471da55e033bb12a1a7f689
DEPS="python3 python3-anyio python3-httpcore2 python3-idna python3-truststore"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-httpcore2 python3-idna python3-truststore"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
