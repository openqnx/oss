# langgraph-sdk: the client of a LangGraph Agent Server -- assistants,
# threads, runs, cron jobs and the store over HTTP (sync and async, httpx),
# run streaming over server-sent events or websockets; also the auth and
# encryption hooks a server imports. JSON through meteorjson. langgraph
# imports it for RemoteGraph and its runtime types.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.4.17
TARBALL=https://files.pythonhosted.org/packages/a1/68/bb3ff8ecfc4160a74f4c1da911881f015f9a91dce53d63b224c9c585da8e/langgraph_sdk-0.4.17-py3-none-any.whl
SHA256=e73b9e9bc5724fd721a39cfe7e4cb8f2d9660595e2c6eb59bb878d271e725561
DEPS="python3 python3-httpx python3-langchain-core python3-langchain-protocol python3-meteorjson python3-websockets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-httpx python3-langchain-core python3-langchain-protocol python3-meteorjson python3-websockets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
