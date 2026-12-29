# sse-starlette: server-sent events for Starlette and FastAPI --
# EventSourceResponse streaming from generators, with pings, client
# disconnect detection and graceful shutdown. Used by the mcp SDK.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.0.1
TARBALL=https://files.pythonhosted.org/packages/35/a0/be6debe162562af0b4cfbe5eaf75b153bd506d10bb7027ee5f559718b5aa/sse_starlette-4.0.1-py3-none-any.whl
SHA256=6541e721b83e15231fff916d9880249e60a857076ef4366e0006b379584074c5
DEPS="python3 python3-anyio python3-starlette"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-starlette"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
