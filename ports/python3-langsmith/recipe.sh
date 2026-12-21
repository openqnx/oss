# langsmith: the LangSmith SDK -- the @traceable decorator, RunTree,
# tracing_context and the Client that sends runs (batched, multipart) to
# a LangSmith server, plus datasets, evaluation and the pytest plugin.
# Tracing is off unless LANGSMITH_TRACING is set; langchain-core imports
# it for its callbacks. JSON through meteorjson, ids through uuid-utils.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.18.0
TARBALL=https://files.pythonhosted.org/packages/89/0e/2f525f7172e8b44fd7d6af5575135fe7607d376c98fed9d56e537241839d/langsmith-0.18.0-py3-none-any.whl
SHA256=60af85be6e2386dcb54f006ef2836e81639e38a6f7ddf7e81a28c06012b6d103
DEPS="python3 python3-anyio python3-distro python3-httpx2 python3-meteorjson python3-packaging python3-pydantic python3-requests python3-requests-toolbelt python3-sniffio python3-typing-extensions python3-uuid-utils python3-websockets python3-xxhash python3-zstandard"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-distro python3-httpx2 python3-meteorjson python3-packaging python3-pydantic python3-requests python3-requests-toolbelt python3-sniffio python3-typing-extensions python3-uuid-utils python3-websockets python3-xxhash python3-zstandard"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
