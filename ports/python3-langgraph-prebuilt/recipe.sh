# langgraph-prebuilt: ready-made LangGraph pieces -- ToolNode (runs the
# tool calls of an AI message, errors as ToolMessages), tools_condition
# and the classic create_react_agent. It imports langgraph itself, which
# depends on it (installed together through python3-langgraph); as on PyPI,
# this package does not name langgraph, so the two do not depend on each
# other in a cycle.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.2.0
TARBALL=https://files.pythonhosted.org/packages/32/3b/5b2323d4d497e529795543cb840ccf2074ac59cc748b0d230a8d3187bade/langgraph_prebuilt-1.2.0-py3-none-any.whl
SHA256=a79f2561fe4731c71b406a68be92d6379e8937a7946e3c4f19b146d58ba6179e
DEPS="python3 python3-langchain-core python3-langgraph-checkpoint"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-langgraph-checkpoint"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
