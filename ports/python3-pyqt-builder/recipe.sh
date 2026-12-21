# PyQt-builder: the build system of PyQt and of other bindings made with sip
# (pyqt-bundle, the pyqtbuild sip project type). Ported by request.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.22.0
TARBALL=https://files.pythonhosted.org/packages/8f/7a/8db0e5590c47f79806f3c14cb653bd551fab9088b816eb72ee97a8ab239f/pyqt_builder-1.22.0-py3-none-any.whl
SHA256=6262feb2898311555bc742c59f5c29647daa80abd4d669061dc6eb4d3f551903
DEPS="python3 python3-packaging python3-sip"
RUNTIME_DEPS="python3 python3-packaging python3-sip"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
