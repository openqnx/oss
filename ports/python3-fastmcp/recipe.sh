# FastMCP: the "fastmcp" distribution carries no code; it installs
# fastmcp-slim with its client and server extras (all of fastmcp's
# dependencies), which is what "pip install fastmcp" gives. The fastmcp
# command comes with fastmcp-slim.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.2.12
TARBALL=https://files.pythonhosted.org/packages/1e/e5/6da6848647633470f66591181f09f3f630adffbd084f06363af35b4e4c74/fastmcp-4.2.12-py3-none-any.whl
SHA256=677b729a200c7fa68a3f5de3acd807dbbeec01c209706a291a72ef6747507de1
DEPS="python3 python3-fastmcp-slim python3-aiofile python3-anyio python3-cachetools python3-certifi python3-cyclopts python3-email-validator python3-exceptiongroup python3-griffelib python3-httpx2 python3-joserfc python3-jsonref python3-jsonschema python3-jsonschema-path python3-mcp python3-mcp-types python3-openapi-pydantic python3-opentelemetry-api python3-packaging python3-platformdirs python3-py-key-value-aio python3-pydantic python3-pydantic-settings python3-pyperclip python3-python-dotenv python3-python-multipart python3-pyyaml python3-rich python3-starlette python3-truststore python3-typing-extensions python3-uncalled-for python3-uvicorn python3-watchfiles python3-websockets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-fastmcp-slim python3-aiofile python3-anyio python3-cachetools python3-certifi python3-cyclopts python3-email-validator python3-exceptiongroup python3-griffelib python3-httpx2 python3-joserfc python3-jsonref python3-jsonschema python3-jsonschema-path python3-mcp python3-mcp-types python3-openapi-pydantic python3-opentelemetry-api python3-packaging python3-platformdirs python3-py-key-value-aio python3-pydantic python3-pydantic-settings python3-pyperclip python3-python-dotenv python3-python-multipart python3-pyyaml python3-rich python3-starlette python3-truststore python3-typing-extensions python3-uncalled-for python3-uvicorn python3-watchfiles python3-websockets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
