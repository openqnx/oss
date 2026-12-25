# bracex: Bash-style brace expansion ({a,b}, {1..10}) for Python.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.4
TARBALL=https://files.pythonhosted.org/packages/e4/4b/b322c5385edcae83de32f8a00cbf573c4d01f300cd45d05f9372fd0da86a/bracex-3.4-py3-none-any.whl
SHA256=75f1957b8ce1f673f3d39adcf2706436a8e8a380b631fdf3f4485fe25623f86f
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
