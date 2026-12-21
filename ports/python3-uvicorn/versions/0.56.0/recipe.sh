# uvicorn: an ASGI web server on asyncio (runs Starlette and FastAPI
# applications). The minimal install: HTTP/1.1 through h11 on the standard
# asyncio event loop. The "standard" extra (uvloop, httptools, websockets,
# watchfiles: C or Rust extensions, and python-dotenv, pyyaml) is optional
# and not required; without it uvicorn serves no WebSockets (--ws none is
# what "auto" then selects) and reloads by polling.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.56.0
TARBALL=https://files.pythonhosted.org/packages/89/03/e02c59c64b5e225d7a277e10586ac3e60ddb3c9ee839ce201313520d914a/uvicorn-0.56.0-py3-none-any.whl
SHA256=978b4f27e7959078085df9213cc290aa1e3eb03de47dbee9dc3522dbd861827d
DEPS="python3 python3-click python3-h11"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click python3-h11"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
