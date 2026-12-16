# sse-starlette: server-sent events for Starlette and FastAPI --
# EventSourceResponse streaming from generators, with pings, client
# disconnect detection and graceful shutdown. Used by the mcp SDK.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.7.1
TARBALL=https://files.pythonhosted.org/packages/78/4d/6b0380b7dbb965b84c3368c0bfd85aa6ba1b9b825e9b8f42b8643efbab11/sse_starlette-3.7.1-py3-none-any.whl
SHA256=c1bb3af0508c6c24cd4ab6257047654bbec01456a424bed36b36e8020cd7a37f
DEPS="python3 python3-anyio python3-starlette"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-starlette"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
