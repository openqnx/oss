# sip: the tool that makes Python bindings for C and C++ libraries (sip-build,
# sip-install, sip-module); PyQt is built with it. Ported by request.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=6.17.5
TARBALL=https://files.pythonhosted.org/packages/23/f8/27a92d2673c8f62905eb3d4a9e113934047a03d8b244702a0ef5169d194e/sip-6.17.5-py3-none-any.whl
SHA256=c59a8a12a59a759b7c4407c4ad47610a92e374e5994dc19bf85e6f5e8ff350b5
DEPS="python3 python3-packaging python3-setuptools"
RUNTIME_DEPS="python3 python3-packaging python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
