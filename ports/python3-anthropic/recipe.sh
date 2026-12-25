# The Anthropic Python SDK: typed clients (sync and async) for the
# Messages API -- tool use, streaming (server-sent events, helpers that
# assemble the final message), token counting, models, batches -- with
# retries and timeouts. HTTP through httpx2, partial tool-input JSON
# through jiter, docstrings of tool functions through docstring-parser;
# opentelemetry-api for its optional tracing.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.25.0
TARBALL=https://files.pythonhosted.org/packages/e6/8a/7ac63290666f8aaa5899d4dee6e89cf8d75076160d3c593a8af5c31b89f7/anthropic-2.25.0-py3-none-any.whl
SHA256=59470fb899e8312fccb0b63314d97787f8b5ac2b2298cf4c8c21afd29a010f2e
DEPS="python3 python3-anyio python3-docstring-parser python3-httpx2 python3-jiter python3-opentelemetry-api python3-pydantic python3-sniffio python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-docstring-parser python3-httpx2 python3-jiter python3-opentelemetry-api python3-pydantic python3-sniffio python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
