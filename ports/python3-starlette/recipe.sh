# Starlette: a small ASGI framework and toolkit -- routing, requests and
# responses, WebSockets, middleware, background tasks, lifespan events.
# It needs only anyio. Optional, each used by one module and only when that
# module is: python-multipart (request.form()), itsdangerous
# (SessionMiddleware), jinja2 (templates), pyyaml (schemas) and httpx2
# (starlette.testclient); all of them are ports here.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.11.2
TARBALL=https://files.pythonhosted.org/packages/4f/c5/fe416a5a1e7666ad242bfe3fc875a3e0bc41636d0dbe55392ea6cabdda36/starlette-1.11.2-py3-none-any.whl
SHA256=90b90d0111f9dee1411d613b4a57efb31e6cd8c3f506efddd5f7b15dd32e1aa1
DEPS="python3 python3-anyio"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
