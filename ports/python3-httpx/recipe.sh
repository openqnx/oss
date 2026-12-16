# httpx: HTTP client with a sync and an async API, on httpcore.
# The command line client (the "httpx" script) needs the optional cli extra
# (click, pygments, rich) and is not installed; HTTP/2, SOCKS and the
# brotli/zstd decoders are optional extras as well.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.29.0
TARBALL=https://files.pythonhosted.org/packages/82/c6/dddba524648da23345e446e6413530474e19e44122dba752d34ae7c4ae57/httpx-0.29.0-py3-none-any.whl
SHA256=6734dcf742ced6e8018e45d3f9f7728975b6b3e1085a24f3e2c056069d858bd1
DEPS="python3 python3-anyio python3-certifi python3-httpcore python3-idna"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-certifi python3-httpcore python3-idna"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
