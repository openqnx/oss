# uvicorn: an ASGI web server on asyncio (runs Starlette and FastAPI
# applications). The minimal install: HTTP/1.1 through h11 on the standard
# asyncio event loop. The "standard" extra (uvloop, httptools, websockets,
# watchfiles: C or Rust extensions, and python-dotenv, pyyaml) is optional
# and not required; without it uvicorn serves no WebSockets (--ws none is
# what "auto" then selects) and reloads by polling.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.58.0
TARBALL=https://files.pythonhosted.org/packages/0c/91/6f86d2781c752382f77f9b7f1dbbbaafd5172e9cc7b36a9804f99a0d9007/uvicorn-0.58.0-py3-none-any.whl
SHA256=438461e63406d4d7688c70cfe5b83ac9bbb3dae0554e653fe4d154c64665603e
DEPS="python3 python3-click python3-h11"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click python3-h11"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
