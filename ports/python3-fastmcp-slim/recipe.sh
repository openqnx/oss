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
VERSION=4.2.12
TARBALL=https://files.pythonhosted.org/packages/76/29/c6c46aa7c2241211f149c7abbabecb96193ed0905e2c0ab8f9b8a0598a20/fastmcp_slim-4.2.12-py3-none-any.whl
SHA256=9f76ccaa55ca779a5cd0e8f332f64965e5a57a5199810515248fd148779da006
DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
