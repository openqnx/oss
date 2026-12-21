# langgraph-checkpoint: the checkpointer interface of LangGraph
# (BaseCheckpointSaver), the in-memory saver and the JsonPlus serializer
# (msgpack through ormsgpack) that stores graph state, messages,
# dataclasses, datetimes and UUIDs.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.4.1
TARBALL=https://files.pythonhosted.org/packages/38/d1/03e832a675854b18db6b948705448663a5a07cbe3d2434402c2d5c4db597/langgraph_checkpoint-4.4.1-py3-none-any.whl
SHA256=d9c837ba72357cb366d83de03fd3418826b45541e4347dcad3b0f6b4e14b8a23
DEPS="python3 python3-langchain-core python3-ormsgpack"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-ormsgpack"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
