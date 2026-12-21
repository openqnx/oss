# langgraph: low-level orchestration of stateful agents -- StateGraph with
# typed state and reducers, conditional edges, Send fan-out, the Pregel
# runtime with checkpointing per thread, time travel through the state
# history, human-in-the-loop interrupt()/Command(resume=), streaming modes
# and subgraphs.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.3.5
TARBALL=https://files.pythonhosted.org/packages/8c/f1/961fcdcc009a73273f1799d335d5af962c628749377b0e6ca6deeb1eb5d0/langgraph-1.3.5-py3-none-any.whl
SHA256=4648dbd433761e0a38049e470225ad17c9163808beb1c8fabc7019f166a2dd14
DEPS="python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
