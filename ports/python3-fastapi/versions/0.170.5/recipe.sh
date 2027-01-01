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
VERSION=0.170.5
TARBALL=https://files.pythonhosted.org/packages/dd/16/275779cc40f1e2c61dd31ac1858ec1828a6c28bece30e70dac5eef4b84bb/fastapi-0.170.5-py3-none-any.whl
SHA256=4db712b65eb88f1017ae91b7ad5d8dc96f8edca97ba57464a721fb18694ca468
DEPS="python3 python3-annotated-doc python3-anyio python3-opentelemetry-api python3-pydantic python3-starlette python3-typing-extensions python3-typing-inspection"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-annotated-doc python3-anyio python3-opentelemetry-api python3-pydantic python3-starlette python3-typing-extensions python3-typing-inspection"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
