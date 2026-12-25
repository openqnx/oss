# mcp_types: the Model Context Protocol wire types (JSON-RPC requests,
# results and notifications, tools, resources, prompts, content blocks)
# as pydantic models, shared by the mcp SDK and FastMCP.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.4.1
TARBALL=https://files.pythonhosted.org/packages/ed/d4/f2a4bf200fc0511a73e198e621ff197f4a851df90f4b9bc1d4afa5beb6ae/mcp_types-2.4.1-py3-none-any.whl
SHA256=7de6ba58ee5448a5609e7b78781c84bea90d6dbf624eaee0f62ff1adc8be8f3a
DEPS="python3 python3-pydantic python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
