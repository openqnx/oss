# langchain: the agent layer of LangChain 1.x -- create_agent (a LangGraph
# tool-calling loop) with middleware hooks (before/after model, human in
# the loop, summarization, retries), init_chat_model("provider:model")
# and init_embeddings. A provider's integration package (langchain-openai,
# langchain-anthropic, langchain-ollama) is imported only when it is used.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.7.0
TARBALL=https://files.pythonhosted.org/packages/a4/ae/ed36e09dd08013b2b84fd723eeab04e4b7d49518543390aeb32bf463e9ba/langchain-1.7.0-py3-none-any.whl
SHA256=5ba88989e2d3f06e25f82f71bbf9f62f1a7813a9363ff532416f21d23552c89e
DEPS="python3 python3-langchain-core python3-langgraph python3-pydantic"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-langgraph python3-pydantic"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
