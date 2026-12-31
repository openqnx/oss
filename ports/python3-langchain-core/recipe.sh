# langchain-core: the base of LangChain -- messages, prompt templates,
# the Runnable interface and the expression language (prompt | model |
# parser, parallel, branch, retry, fallbacks), chat model and LLM base
# classes with fake models for tests, output parsers (string, JSON with
# streaming partials, pydantic), tools (@tool, JSON schema), documents,
# callbacks and tracing hooks.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.8
TARBALL=https://files.pythonhosted.org/packages/be/69/8db7e923dbb296cff5d16ff27c52fc524aff977a7b4a7ec0ee427be2253c/langchain_core-1.9.8-py3-none-any.whl
SHA256=3185da87973748b3218a18e6c15333112f21c9d862bb0597c5d9ff6bc8e6997f
DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
