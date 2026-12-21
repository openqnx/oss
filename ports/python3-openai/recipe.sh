# The OpenAI Python SDK: typed clients (sync and async) for chat
# completions, the Responses API, embeddings, files, models and the rest
# of the OpenAI REST API, with streaming (server-sent events), structured
# output parsed into pydantic models, retries with backoff and timeouts.
# Also talks to any OpenAI-compatible server (base_url), e.g. a local
# llama.cpp or vLLM. HTTP through httpx2, partial JSON through jiter.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.74.1
TARBALL=https://files.pythonhosted.org/packages/b3/a5/1769fc64d784b4678f0d7b385aad5fd2789edcfa3cd4423bdfb2ee64c579/openai-3.74.1-py3-none-any.whl
SHA256=9ec74ea45877387c6eb84c18eeedf2b7ca1327cd164d1a3abe1cb0d36cd28c6a
DEPS="python3 python3-anyio python3-httpx2 python3-jiter python3-pydantic python3-sniffio python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-httpx2 python3-jiter python3-pydantic python3-sniffio python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
