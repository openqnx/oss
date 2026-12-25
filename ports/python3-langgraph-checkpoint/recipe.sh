# langgraph-checkpoint: the checkpointer interface of LangGraph
# (BaseCheckpointSaver), the in-memory saver and the JsonPlus serializer
# (msgpack through ormsgpack) that stores graph state, messages,
# dataclasses, datetimes and UUIDs.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.4.2
TARBALL=https://files.pythonhosted.org/packages/c8/38/0db79d7282d4b981ca1a90e485d47d5b76ea8a9e32e231f6968ac434f0b0/langgraph_checkpoint-4.4.2-py3-none-any.whl
SHA256=fa1db23d1c4754875950dc8a9b26b8848ce85737011f29a187a5011e047b63c6
DEPS="python3 python3-langchain-core python3-ormsgpack"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-ormsgpack"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
