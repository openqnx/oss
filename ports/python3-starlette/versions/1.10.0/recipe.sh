# Starlette: a small ASGI framework and toolkit -- routing, requests and
# responses, WebSockets, middleware, background tasks, lifespan events.
# It needs only anyio. Optional, each used by one module and only when that
# module is: python-multipart (request.form()), itsdangerous
# (SessionMiddleware), jinja2 (templates), pyyaml (schemas) and httpx2
# (starlette.testclient); all of them are ports here.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.10.0
TARBALL=https://files.pythonhosted.org/packages/88/2e/947cfe02def9371c07cd5bf5b6b61c829e9aecb9904db02a66cfafbc1eec/starlette-1.10.0-py3-none-any.whl
SHA256=478c0ab3b4ced6e82719849c118fa406f0278a3499c1a898cd15cd31bdc38ce4
DEPS="python3 python3-anyio"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
