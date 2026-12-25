# langgraph: low-level orchestration of stateful agents -- StateGraph with
# typed state and reducers, conditional edges, Send fan-out, the Pregel
# runtime with checkpointing per thread, time travel through the state
# history, human-in-the-loop interrupt()/Command(resume=), streaming modes
# and subgraphs.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.3.6
TARBALL=https://files.pythonhosted.org/packages/9f/99/5017f6757974ebedb130f564814ce21e8daf083279e1ead445b707519eff/langgraph-1.3.6-py3-none-any.whl
SHA256=08916aa216b6da82669f1e4d733633ab32248398696c43eb60a0148c175b03d7
DEPS="python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
