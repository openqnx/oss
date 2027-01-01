# The OpenAI Python SDK: typed clients (sync and async) for chat
# completions, the Responses API, embeddings, files, models and the rest
# of the OpenAI REST API, with streaming (server-sent events), structured
# output parsed into pydantic models, retries with backoff and timeouts.
# Also talks to any OpenAI-compatible server (base_url), e.g. a local
# llama.cpp or vLLM. HTTP through httpx2, partial JSON through jiter.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.77.0
TARBALL=https://files.pythonhosted.org/packages/46/3a/b2541b0d7d6b5575cc77c568c01541d217db25d7357a6c58cce0739bfd3e/openai-3.77.0-py3-none-any.whl
SHA256=c3681a5d0a06f008d4f7e739305813d51a860b6344aa8271846315f1fab8929d
DEPS="python3 python3-anyio python3-httpx2 python3-jiter python3-pydantic python3-sniffio python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-httpx2 python3-jiter python3-pydantic python3-sniffio python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
