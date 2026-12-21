# scikit-build-core: the PEP 517 build backend for CMake projects.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console scripts are written as launchers (qnx_py_scripts).
VERSION=1.2.1
TARBALL=https://files.pythonhosted.org/packages/08/1e/0ac5e3c44ef24524b8baa4935230f1d6b30e664b33ec9bab101fe96539bb/scikit_build_core-1.2.1-py3-none-any.whl
SHA256=e90df8cb74c7e5a8419f3228bc89001a93ec4d51e7f39c7170f2e28e76e2e998
DEPS="python3 python3-packaging python3-pathspec"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-packaging python3-pathspec"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
