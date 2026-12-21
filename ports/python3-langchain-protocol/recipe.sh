# langchain-protocol: typed dictionaries of the LangChain agent streaming
# protocol (content blocks, tool calls, deltas, stream events), generated
# from its CDDL schema. Used by langchain-core and langgraph-sdk.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.0.22
TARBALL=https://files.pythonhosted.org/packages/71/0a/e96b6ca3b5a7d91af31fd82aee42e65beb6bbe884587e27df5460feee486/langchain_protocol-0.0.22-py3-none-any.whl
SHA256=d264998a507b735320c15a7b366051cbf41e21f771bea1b03a911f2c58af02e7
DEPS="python3 python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
