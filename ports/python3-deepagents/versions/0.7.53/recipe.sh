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
VERSION=0.7.53
TARBALL=https://files.pythonhosted.org/packages/d9/43/09bd18bcf5d4a02c70b570b1f8cdaabe75223cefc7e39beba3e44901000c/deepagents-0.7.53-py3-none-any.whl
SHA256=4c8010a960a0b916df27658774270ce2d4ce96aebbb1f561742dbea7c283d9a7
DEPS="python3 python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
