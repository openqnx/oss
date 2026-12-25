# langchain-core: the base of LangChain -- messages, prompt templates,
# the Runnable interface and the expression language (prompt | model |
# parser, parallel, branch, retry, fallbacks), chat model and LLM base
# classes with fake models for tests, output parsers (string, JSON with
# streaming partials, pydantic), tools (@tool, JSON schema), documents,
# callbacks and tracing hooks.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.6
TARBALL=https://files.pythonhosted.org/packages/2b/93/d5b02dc907926feacdf92d2d934e578c302d0ee67e7a48de523d01ff48f6/langchain_core-1.9.6-py3-none-any.whl
SHA256=d9ea6c5c1740cebb045b0f9d7bf05108d751ffcc97864ace27de62507048d275
DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
