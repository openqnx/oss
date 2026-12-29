# coverage: code coverage measurement for Python (the pure-Python tracer; no C tracer).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=7.18.0
TARBALL=https://files.pythonhosted.org/packages/17/f6/f3064179ce394e3013e95d0c04b9c479893b0ae59cba2a3da35e82618065/coverage-7.18.0-py3-none-any.whl
SHA256=b4f867fe47373534b6caed43cbe3882a0f14766aa272e448a1cfc78595538185
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
