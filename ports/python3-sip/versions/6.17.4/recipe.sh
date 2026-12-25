# sip: the tool that makes Python bindings for C and C++ libraries (sip-build,
# sip-install, sip-module); PyQt is built with it. Ported by request.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=6.17.4
TARBALL=https://files.pythonhosted.org/packages/01/df/449e77be3d2fca4bd12a8ec3453bdfe6871e7cc63e118762c837cc501ea0/sip-6.17.4-py3-none-any.whl
SHA256=10abada6fa19d540e391e89c0368945882fb7b4d0d963bbf09ac22c11dae1357
DEPS="python3 python3-packaging python3-setuptools"
RUNTIME_DEPS="python3 python3-packaging python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
