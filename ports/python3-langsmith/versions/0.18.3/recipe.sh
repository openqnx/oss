# langsmith: the LangSmith SDK -- the @traceable decorator, RunTree,
# tracing_context and the Client that sends runs (batched, multipart) to
# a LangSmith server, plus datasets, evaluation and the pytest plugin.
# Tracing is off unless LANGSMITH_TRACING is set; langchain-core imports
# it for its callbacks. JSON through meteorjson, ids through uuid-utils.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.18.3
TARBALL=https://files.pythonhosted.org/packages/3d/3c/11c945389ba11d23ca0911ba7949e1c5042ad189b535581b40a3cc34c493/langsmith-0.18.3-py3-none-any.whl
SHA256=fd99931696dc588e0272f9fe71d50af503b6da11ad8cb8f1b75f7a3b791149a2
DEPS="python3 python3-anyio python3-distro python3-httpx2 python3-meteorjson python3-packaging python3-pydantic python3-requests python3-requests-toolbelt python3-sniffio python3-typing-extensions python3-uuid-utils python3-websockets python3-xxhash python3-zstandard"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anyio python3-distro python3-httpx2 python3-meteorjson python3-packaging python3-pydantic python3-requests python3-requests-toolbelt python3-sniffio python3-typing-extensions python3-uuid-utils python3-websockets python3-xxhash python3-zstandard"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
