# The Model Context Protocol SDK for Python: MCP servers (MCPServer with
# tools, resources and prompts, or the low-level server) and clients, over
# stdio, Streamable HTTP (Starlette + uvicorn, server-sent events through
# sse-starlette) and in process; OAuth helpers (pyjwt with cryptography).
# The wire types are the separate mcp-types package. The "mcp" command
# needs typer (the cli extra), which is not ported, so no launcher is
# installed.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.3.0
TARBALL=https://files.pythonhosted.org/packages/20/d7/4a2878f128df729db3ca04e71bfce26405cc2e0c9ebe19c592feeb4c61b9/mcp-2.3.0-py3-none-any.whl
SHA256=dd0c44c089d16453e8ae31a3877a0054d7a2314caaa81f5e0541b9b1734b2377
DEPS="python3 python3-anyio python3-cryptography python3-httpx2 python3-jsonschema python3-mcp-types python3-opentelemetry-api python3-pydantic python3-pyjwt python3-python-multipart python3-sse-starlette python3-starlette python3-typing-extensions python3-typing-inspection python3-uvicorn"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-cryptography python3-httpx2 python3-jsonschema python3-mcp-types python3-opentelemetry-api python3-pydantic python3-pyjwt python3-python-multipart python3-sse-starlette python3-starlette python3-typing-extensions python3-typing-inspection python3-uvicorn"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
