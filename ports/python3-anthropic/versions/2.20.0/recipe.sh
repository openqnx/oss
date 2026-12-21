# The Anthropic Python SDK: typed clients (sync and async) for the
# Messages API -- tool use, streaming (server-sent events, helpers that
# assemble the final message), token counting, models, batches -- with
# retries and timeouts. HTTP through httpx2, partial tool-input JSON
# through jiter, docstrings of tool functions through docstring-parser;
# opentelemetry-api for its optional tracing.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.20.0
TARBALL=https://files.pythonhosted.org/packages/d7/e3/65da88f8df1e30b7089f6109f56277b88ab68c58eccfdcd0c784a9fec4b2/anthropic-2.20.0-py3-none-any.whl
SHA256=0aeaf59a2136432f2eb56cb99c4567c0e3fb1f844f6a6809fa4b49ab562f88f9
DEPS="python3 python3-anyio python3-docstring-parser python3-httpx2 python3-jiter python3-opentelemetry-api python3-pydantic python3-sniffio python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-docstring-parser python3-httpx2 python3-jiter python3-opentelemetry-api python3-pydantic python3-sniffio python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
