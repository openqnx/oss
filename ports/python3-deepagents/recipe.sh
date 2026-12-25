# deepagents: create_deep_agent() -- a langchain agent with a file system
# (ls, read_file, write_file, edit_file, glob, grep; kept in the graph
# state, on disk or in a store), subagents through a task tool, context
# summarization and model profiles. The model is any chat model or a
# "provider:model" string; with none it defaults to ChatAnthropic.
# Left out: langchain-google-genai, which deepagents declares but only
# imports when a "google_genai:..." model string is given (through
# langchain's init_chat_model); it would bring google-genai and google-auth
# (rsa, pyasn1-modules) and needs tenacity < 9.2. Such a model string gives
# an ImportError naming the package; other providers work.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.7.56
TARBALL=https://files.pythonhosted.org/packages/49/fe/3b83b69dfff70ab14042607fcaa31c89db1fb0b7cbfbf025b2b95c35ad4f/deepagents-0.7.56-py3-none-any.whl
SHA256=a806f0f5c30ff95e916a9af93ebe56676c13f52e7b3df26ba1f2dbe0d01cfb1c
DEPS="python3 python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
