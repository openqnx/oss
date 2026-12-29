# FastAPI: a web framework for building APIs from Python type hints --
# request validation and serialization with pydantic, dependency
# injection, security schemes, WebSockets, and an OpenAPI 3.1 schema with
# its documentation pages -- on Starlette, served by any ASGI server such
# as uvicorn. Forms and uploads need python-multipart; starlette.testclient
# needs httpx2; both are ports here. The "fastapi" command needs
# fastapi-cli, which is not ported, so no launcher is installed.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.168.4
TARBALL=https://files.pythonhosted.org/packages/39/36/29dcafbb49f78f9aa9b421c2f3594de4490cff8e69edeb464cdf4ce4b2ae/fastapi-0.168.4-py3-none-any.whl
SHA256=93a769d406576581ac037d6f4b6a16f065b6a010f4749175a11a20506cafaf66
DEPS="python3 python3-annotated-doc python3-anyio python3-opentelemetry-api python3-pydantic python3-starlette python3-typing-extensions python3-typing-inspection"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-annotated-doc python3-anyio python3-opentelemetry-api python3-pydantic python3-starlette python3-typing-extensions python3-typing-inspection"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
