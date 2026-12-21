# The Anthropic Python SDK: typed clients (sync and async) for the
# Messages API -- tool use, streaming (server-sent events, helpers that
# assemble the final message), token counting, models, batches -- with
# retries and timeouts. HTTP through httpx2, partial tool-input JSON
# through jiter, docstrings of tool functions through docstring-parser;
# opentelemetry-api for its optional tracing.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.23.0
TARBALL=https://files.pythonhosted.org/packages/ae/f2/3bf0585becb2fffe1f425383ef8165bd4d5d34d40f67f1c8f6f8e151f8d8/anthropic-2.23.0-py3-none-any.whl
SHA256=1a3dd47a77667a093bf5011a004ec481710389c69e9e34f2cdf5d57a2263dcb8
DEPS="python3 python3-anyio python3-docstring-parser python3-httpx2 python3-jiter python3-opentelemetry-api python3-pydantic python3-sniffio python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-docstring-parser python3-httpx2 python3-jiter python3-opentelemetry-api python3-pydantic python3-sniffio python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
