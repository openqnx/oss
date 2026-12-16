# The Ollama Python client: chat, generate, embed, model management (list,
# show, pull, push, create, delete) against an Ollama server, sync and
# async, with streaming of newline-delimited JSON, tools described from
# Python functions, and structured output from a JSON schema.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.6.5
TARBALL=https://files.pythonhosted.org/packages/07/8a/5566abb4bd6c283be2c1bf10f9d2a82cca1634bb4a98461f7abef0b4e5b6/ollama-0.6.5-py3-none-any.whl
SHA256=0f728db8cfe36eb84e7b0cecdc320033dd6a9ccd4444fd0fdb82fd06c07fca8c
DEPS="python3 python3-httpx python3-pydantic"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-httpx python3-pydantic"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
