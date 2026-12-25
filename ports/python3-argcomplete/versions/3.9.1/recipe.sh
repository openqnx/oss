# argcomplete: bash tab completion for argparse.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.9.1
TARBALL=https://files.pythonhosted.org/packages/2c/77/2beca712cbe28d13c3f5a67abcd83e0903727bdd45b2a3c9a2506bab8bd3/argcomplete-3.9.1-py3-none-any.whl
SHA256=5bb5a4babbc5d57d2a5a935a3fd2f544f81085ef0102ef47be573f88b5ac2b21
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
