# Starlette: a small ASGI framework and toolkit -- routing, requests and
# responses, WebSockets, middleware, background tasks, lifespan events.
# It needs only anyio. Optional, each used by one module and only when that
# module is: python-multipart (request.form()), itsdangerous
# (SessionMiddleware), jinja2 (templates), pyyaml (schemas) and httpx2
# (starlette.testclient); all of them are ports here.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.11.1
TARBALL=https://files.pythonhosted.org/packages/35/70/1534f824662a75d52de400e00ad5e83b1b8f9e9922fa7e691cb2188abbf7/starlette-1.11.1-py3-none-any.whl
SHA256=46888dc77b765c260339ff1e0a60e99af9b3b7b2c99406f82659aa38d2fa289a
DEPS="python3 python3-anyio"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
