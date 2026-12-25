# httpx2: HTTP client with a sync and an async API, on httpcore2 -- the
# maintained continuation of httpx under a new import name (huggingface-hub
# and Starlette's test client use it; httpx stays installable next to it).
# The command line client (the "httpx2" script) needs the optional cli extra
# (click, pygments, rich) and is not installed; HTTP/2, SOCKS, WebSockets
# (wsproto) and the brotli/zstd decoders are optional extras as well.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.18.2
TARBALL=https://files.pythonhosted.org/packages/89/cf/47238c5b6763fb4467dd13e2b5a2c17b95bf96838280421a8f9818655c9b/httpx2-2.18.2-py3-none-any.whl
SHA256=fd5a5442460e9ee9ca8c20cb8a804353a6405b53ede0deb63eecc530e357acc9
DEPS="python3 python3-anyio python3-httpcore2 python3-idna python3-truststore"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-httpcore2 python3-idna python3-truststore"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
