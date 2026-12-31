# sse-starlette: server-sent events for Starlette and FastAPI --
# EventSourceResponse streaming from generators, with pings, client
# disconnect detection and graceful shutdown. Used by the mcp SDK.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.0.0
TARBALL=https://files.pythonhosted.org/packages/19/85/a2172fa76f52ed61a6d81b7a9e4762f4d0de4fc1bbcb01d3950d0dacea99/sse_starlette-5.0.0-py3-none-any.whl
SHA256=b661fdea3bca44a2f5e3c0bfdcdab74437ae2562351e65dd14322acbe27608fd
DEPS="python3 python3-anyio python3-starlette"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-starlette"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
