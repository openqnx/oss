# langchain-anthropic: ChatAnthropic on the Anthropic SDK -- messages with
# system prompts, streaming, tool calling, structured output, prompt
# caching and extended thinking blocks; base_url for a proxy or gateway.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.1
TARBALL=https://files.pythonhosted.org/packages/b1/0b/cda0733f11a50a0d2cc7eed28811f5027573b567f9efe3e9935dffdc0442/langchain_anthropic-1.9.1-py3-none-any.whl
SHA256=228546f3526b4155c112b7b973e259721f158375f5919c29f907301fb0f69a1b
DEPS="python3 python3-anthropic python3-langchain-core python3-pydantic"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-anthropic python3-langchain-core python3-pydantic"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
