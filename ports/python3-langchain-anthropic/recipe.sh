# langchain-anthropic: ChatAnthropic on the Anthropic SDK -- messages with
# system prompts, streaming, tool calling, structured output, prompt
# caching and extended thinking blocks; base_url for a proxy or gateway.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.3
TARBALL=https://files.pythonhosted.org/packages/91/42/c99e0c0bba0ea95be23514e2ffab9f4af9e5fbe91dea266d1567a2400727/langchain_anthropic-1.9.3-py3-none-any.whl
SHA256=6e3d2b18407917ea4bababe06e6d5990274a8cb1c0db45a81058b38a4ca73ce2
DEPS="python3 python3-anthropic python3-langchain-core python3-pydantic"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anthropic python3-langchain-core python3-pydantic"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
