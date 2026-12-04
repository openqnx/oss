# PyQt-builder: the build system of PyQt and of other bindings made with sip
# (pyqt-bundle, the pyqtbuild sip project type). Ported by request.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.21.0
TARBALL=https://files.pythonhosted.org/packages/f3/d8/2a70fabebb7d84a0a94dca13e8102090042593d34125343f2e9d806e63de/pyqt_builder-1.21.0-py3-none-any.whl
SHA256=c36aafc1230e278caf1b28271b9964e85397a5092cc51f3c1c090d7c037edc7f
DEPS="python3 python3-packaging python3-sip"
RUNTIME_DEPS="python3 python3-packaging python3-sip"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
