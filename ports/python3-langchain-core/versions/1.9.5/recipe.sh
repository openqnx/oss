# langchain-core: the base of LangChain -- messages, prompt templates,
# the Runnable interface and the expression language (prompt | model |
# parser, parallel, branch, retry, fallbacks), chat model and LLM base
# classes with fake models for tests, output parsers (string, JSON with
# streaming partials, pydantic), tools (@tool, JSON schema), documents,
# callbacks and tracing hooks.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.5
TARBALL=https://files.pythonhosted.org/packages/7b/8f/1041557ebf6acb3a9e11e802216e2a79479a951409165fa11eb0f46a2b36/langchain_core-1.9.5-py3-none-any.whl
SHA256=4547d020187d68b430185647b6ab07ae9005a422e42e4d7198b50b9e4e33be3f
DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
