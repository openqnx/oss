# The OpenAI Python SDK: typed clients (sync and async) for chat
# completions, the Responses API, embeddings, files, models and the rest
# of the OpenAI REST API, with streaming (server-sent events), structured
# output parsed into pydantic models, retries with backoff and timeouts.
# Also talks to any OpenAI-compatible server (base_url), e.g. a local
# llama.cpp or vLLM. HTTP through httpx2, partial JSON through jiter.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.76.1
TARBALL=https://files.pythonhosted.org/packages/f3/61/ece77de9ae7836ad65189d32c01ad19cb646e65fb3255d77ba7e7c919796/openai-3.76.1-py3-none-any.whl
SHA256=7f19d5b371e35f9b95d78b1c2102ce50081dae78ff322d920bdc5b1a9de25eb8
DEPS="python3 python3-anyio python3-httpx2 python3-jiter python3-pydantic python3-sniffio python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-httpx2 python3-jiter python3-pydantic python3-sniffio python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
