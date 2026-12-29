# The FastMCP framework (the code behind the fastmcp package): MCP servers
# from decorated Python functions, with Context (progress, logging,
# sampling), mounting and proxying of servers, middleware, authentication
# (JWT verification with joserfc), OpenAPI/FastAPI import, and clients for
# every transport. Its base dependencies are named here; the client and
# server extras (everything a server or the fastmcp command imports) are
# the dependencies of the fastmcp port, as with pip.
# Its console script, fastmcp, is written as a launcher in bin/
# (qnx_py_scripts); it needs the fastmcp port's dependencies.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.2.10
TARBALL=https://files.pythonhosted.org/packages/ef/1b/79540a36ae7a96785e2dab0967fc3462abb9f58cf268b37c56fd16b8c57d/fastmcp_slim-4.2.10-py3-none-any.whl
SHA256=9f766c00705f6922cd005a5d177439dc7957538ef4870457b9ca7b85b918b2d5
DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
