# soupsieve: CSS selectors for Beautiful Soup (select, match, filter).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.1.5
TARBALL=https://files.pythonhosted.org/packages/c5/3b/91a60d8304276888a5f4cbf0430de9d8fe68e5ac15e0721f858d368c4011/soupsieve-4.1.5-py3-none-any.whl
SHA256=dc826c879da19a5f4bac5bc326dbf02972eaae9fb63da33737ffa176112e073e
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
