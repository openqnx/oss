# sse-starlette: server-sent events for Starlette and FastAPI --
# EventSourceResponse streaming from generators, with pings, client
# disconnect detection and graceful shutdown. Used by the mcp SDK.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.0.1
TARBALL=https://files.pythonhosted.org/packages/a4/e8/b412574d156627f6f5af0a42a2c4018a0559b6986f80157c6cca1e0299e7/sse_starlette-5.0.1-py3-none-any.whl
SHA256=1304e33a72c74c4f226f8dd14a4954906689d0e634c56d9a047f53b0096e3dd3
DEPS="python3 python3-anyio python3-starlette"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-starlette"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
