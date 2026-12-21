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
VERSION=4.2.8
TARBALL=https://files.pythonhosted.org/packages/fd/82/ca6fada3a6dec4fe2c97d24f090f49a5f91088d544c80131779f8abe2e22/fastmcp_slim-4.2.8-py3-none-any.whl
SHA256=632d10e3c5e9436c9deff8704559e4e695a73f50b8d1b054db56e5de8dd27040
DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
