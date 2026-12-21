# langchain-openai: ChatOpenAI (chat completions and the Responses API,
# streaming, tool calling, structured output), OpenAIEmbeddings and the
# Azure variants, on the OpenAI SDK; base_url points it at any
# OpenAI-compatible server (llama.cpp, vLLM). Token counting through
# tiktoken downloads its encodings on first use (see python3-tiktoken).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.8.11
TARBALL=https://files.pythonhosted.org/packages/ea/0d/58bcea6390e5996f6281279db84725545bb648f124fe3c9ddc6bfa3b68ef/langchain_openai-1.8.11-py3-none-any.whl
SHA256=0c526ad2803b02a080cbb8fa26512bafa9fe663bfe7130a1154d1cecfd40c1f5
DEPS="python3 python3-certifi python3-langchain-core python3-openai python3-tiktoken"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-certifi python3-langchain-core python3-openai python3-tiktoken"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
