# filelock: a platform independent file lock.
# Version 3.x: virtualenv 20 asks for filelock<4.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.4.2
TARBALL=https://files.pythonhosted.org/packages/9a/79/1d12bfbd90d57f163e456ee402d6624255077ad704484b03725dd0a84fa6/filelock-4.4.2-py3-none-any.whl
SHA256=6387bd4d45630542a034e393a66e014c9b65a31c5f384b8bdbe383084d9ff55d
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
