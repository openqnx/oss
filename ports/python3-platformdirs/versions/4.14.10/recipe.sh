# platformdirs: the platform's user and site data/config/cache directories.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.14.10
TARBALL=https://files.pythonhosted.org/packages/30/d1/e53f93d1c9aa896c5ac3519fe96f159a04b7f2c141ffe44c5791014ea0ac/platformdirs-4.14.10-py3-none-any.whl
SHA256=07e98f10d92bf06a67da3ed7c0ddaf972b44d2325294e42e63bf7ac56eb98207
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
