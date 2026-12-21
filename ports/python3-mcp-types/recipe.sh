# mcp_types: the Model Context Protocol wire types (JSON-RPC requests,
# results and notifications, tools, resources, prompts, content blocks)
# as pydantic models, shared by the mcp SDK and FastMCP.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.4.0
TARBALL=https://files.pythonhosted.org/packages/b5/05/be50b2e8ee105ed4b414db224b3c27dff371275c4f8c403def8ddefb7b40/mcp_types-2.4.0-py3-none-any.whl
SHA256=d1506a9032d6f94fb3b7adaf00cd63315e7c73e7c19a43bbb1f22634daf48c7d
DEPS="python3 python3-pydantic python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
