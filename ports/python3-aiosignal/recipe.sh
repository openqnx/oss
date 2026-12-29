# aiosignal: Signal, a list of asynchronous callbacks that is frozen
# before use and then awaited with send(); aiohttp's application and client
# tracing signals (on_startup, on_response_prepare, ...).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.4.0
TARBALL=https://files.pythonhosted.org/packages/fb/76/641ae371508676492379f16e2fa48f4e2c11741bd63c48be4b12a6b09cba/aiosignal-1.4.0-py3-none-any.whl
SHA256=053243f8b92b990551949e63930a839ff0cf0b0ebbe0597b0f3fb19e1a0fe82e
DEPS="python3 python3-frozenlist"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: frozenlist >= 1.1.0).
RUNTIME_DEPS="python3 python3-frozenlist"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
