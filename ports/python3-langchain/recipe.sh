# langchain: the agent layer of LangChain 1.x -- create_agent (a LangGraph
# tool-calling loop) with middleware hooks (before/after model, human in
# the loop, summarization, retries), init_chat_model("provider:model")
# and init_embeddings. A provider's integration package (langchain-openai,
# langchain-anthropic, langchain-ollama) is imported only when it is used.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.7.1
TARBALL=https://files.pythonhosted.org/packages/6e/60/69fe7376f889c43d2c99e7368eaaeefdb9a908ebababc3861c902fd98050/langchain-1.7.1-py3-none-any.whl
SHA256=23d3d32b8e8b1eb0409f14d27acf0edbfd606831ee3cfc43ed9e5cfc56cec9fa
DEPS="python3 python3-langchain-core python3-langgraph python3-pydantic"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-langgraph python3-pydantic"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
