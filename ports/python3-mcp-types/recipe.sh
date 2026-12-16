# mcp_types: the Model Context Protocol wire types (JSON-RPC requests,
# results and notifications, tools, resources, prompts, content blocks)
# as pydantic models, shared by the mcp SDK and FastMCP.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.3.0
TARBALL=https://files.pythonhosted.org/packages/ce/48/32583066b155bb5d4507e7887dc88ee23118cc4de8e2a12870c49719e2a8/mcp_types-2.3.0-py3-none-any.whl
SHA256=968efdbdaedfab06adae40d378a34395f1090c5921d4be3c9cde283aaf76d91d
DEPS="python3 python3-pydantic python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
