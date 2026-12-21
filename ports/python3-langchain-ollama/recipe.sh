# langchain-ollama: ChatOllama, OllamaLLM and OllamaEmbeddings on the
# ollama client -- a local or remote Ollama server (base_url), streaming,
# tool calling and structured output.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.2.0
TARBALL=https://files.pythonhosted.org/packages/69/8d/c14e9c49f1cfc210c9f48e0a84f51c5df1fa92e5a99b9d45915ca5f09e98/langchain_ollama-1.2.0-py3-none-any.whl
SHA256=c0618c6557dd80aeb3a061433a7cb28bd0f45e2762cb4c9793d9542c127874ea
DEPS="python3 python3-langchain-core python3-ollama"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-ollama"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
