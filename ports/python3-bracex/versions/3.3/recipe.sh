# bracex: Bash-style brace expansion ({a,b}, {1..10}) for Python.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.3
TARBALL=https://files.pythonhosted.org/packages/df/6e/b660069dcfb32f365e8cb32f8e48e43ee95579793dd893ce7c3356376a80/bracex-3.3-py3-none-any.whl
SHA256=a8d16ccfe690758fda1d82da2301e7f368a9925a76fe83986d218eacb13af0e9
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
