# sip: the tool that makes Python bindings for C and C++ libraries (sip-build,
# sip-install, sip-module); PyQt is built with it. Ported by request.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=6.17.3
TARBALL=https://files.pythonhosted.org/packages/e2/d9/6069bdd7be065166ce0b24f386b1f056a97aa39b4d4261fcd91ebe31f308/sip-6.17.3-py3-none-any.whl
SHA256=6a29643f93415c21c6175c7fda86034fdc215736bea283eea3dc732eb036efe4
DEPS="python3 python3-packaging python3-setuptools"
RUNTIME_DEPS="python3 python3-packaging python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
