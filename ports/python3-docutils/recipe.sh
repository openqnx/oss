# docutils: Python documentation utilities.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.23.1
TARBALL=https://files.pythonhosted.org/packages/be/fd/feddc9e9b09e73ae49bca0e684b3ac24527e8d14b19acdebb5d9ca25599d/docutils-0.23.1-py3-none-any.whl
SHA256=08633ce67a7bf227823a363043f0b0e7b6d731e473276349f3a44f5cba39b0e4
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
