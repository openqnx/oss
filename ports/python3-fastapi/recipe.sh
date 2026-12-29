# FastAPI: a web framework for building APIs from Python type hints --
# request validation and serialization with pydantic, dependency
# injection, security schemes, WebSockets, and an OpenAPI 3.1 schema with
# its documentation pages -- on Starlette, served by any ASGI server such
# as uvicorn. Forms and uploads need python-multipart; starlette.testclient
# needs httpx2; both are ports here. The "fastapi" command needs
# fastapi-cli, which is not ported, so no launcher is installed.
# app.mcp() (the "mcp" extra) imports fastmcp when it is called and wants
# fastmcp-slim >= 4.2.11; it is optional and not a dependency here.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.169.1
TARBALL=https://files.pythonhosted.org/packages/4d/44/56f322228e3be06180d3576bb4fed44d6c0568aab628181b5cf58c209a5e/fastapi-0.169.1-py3-none-any.whl
SHA256=36fc8b54417050d6f22dda732c604764e0a433130430019cca8b9ade5ebca995
DEPS="python3 python3-annotated-doc python3-anyio python3-opentelemetry-api python3-pydantic python3-starlette python3-typing-extensions python3-typing-inspection"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-annotated-doc python3-anyio python3-opentelemetry-api python3-pydantic python3-starlette python3-typing-extensions python3-typing-inspection"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
