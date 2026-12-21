# GYP (gyp-next, the maintained fork used by Node.js): "Generate Your
# Projects", turns .gyp files into Makefiles or Ninja files.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
VERSION=0.23.0
TARBALL=https://files.pythonhosted.org/packages/34/fd/92a782d70ad64ced3c3701053064a8e3c2f75d850bb39e2163ba51951a13/gyp_next-0.23.0-py3-none-any.whl
SHA256=641e81217fa992f572e5248ea70142900e518948adb71ca338bb01654e6aa921
DEPS="python3 python3-packaging python3-setuptools"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-packaging python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
