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
VERSION=4.2.11
TARBALL=https://files.pythonhosted.org/packages/24/9a/136f034a821ce1382911ebae93a5a5f27407a36da4b5760db5824afdacc7/fastmcp_slim-4.2.11-py3-none-any.whl
SHA256=a7ca6d08c609a645ffb8931c37b4a5c7efbabdc8a965871f9ae3885c658e3649
DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
