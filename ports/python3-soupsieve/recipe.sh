# soupsieve: CSS selectors for Beautiful Soup (select, match, filter).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.1.6
TARBALL=https://files.pythonhosted.org/packages/68/61/738a07f9d9db838bb0b81d3c99f3e0c812cbff141863174fcd6d5dea5517/soupsieve-4.1.6-py3-none-any.whl
SHA256=85558f511c7d71e6695637939f3ff5997d54100abeca44df0d02903fe9368808
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
