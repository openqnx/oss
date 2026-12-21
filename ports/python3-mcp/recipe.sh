# The Model Context Protocol SDK for Python: MCP servers (MCPServer with
# tools, resources and prompts, or the low-level server) and clients, over
# stdio, Streamable HTTP (Starlette + uvicorn, server-sent events through
# sse-starlette) and in process; OAuth helpers (pyjwt with cryptography).
# The wire types are the separate mcp-types package. The "mcp" command
# needs typer (the cli extra), which is not ported, so no launcher is
# installed.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.4.0
TARBALL=https://files.pythonhosted.org/packages/46/42/90d1c636f34f05596c35acbc32065f0858de7d4aa266a73c4048e15fbff3/mcp-2.4.0-py3-none-any.whl
SHA256=17eaeb940d1f8e379b9fd18af621f33cfcafc6928a17b28bfe51285c58565875
DEPS="python3 python3-anyio python3-cryptography python3-httpx2 python3-jsonschema python3-mcp-types python3-opentelemetry-api python3-pydantic python3-pyjwt python3-python-multipart python3-sse-starlette python3-starlette python3-typing-extensions python3-typing-inspection python3-uvicorn"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-cryptography python3-httpx2 python3-jsonschema python3-mcp-types python3-opentelemetry-api python3-pydantic python3-pyjwt python3-python-multipart python3-sse-starlette python3-starlette python3-typing-extensions python3-typing-inspection python3-uvicorn"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
