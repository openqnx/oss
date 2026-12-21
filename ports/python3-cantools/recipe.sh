# cantools: CAN database tools -- reads and writes DBC, KCD, SYM, ARXML and
# CDD files, encodes and decodes messages by their signals, and the
# `cantools` command (decode, monitor, dump, convert, generate C source,
# plot). With python3-can: tester and monitor on a bus (on QNX the socketcan
# interface on qnx-socketcan's buses). Pure Python: the published wheel is
# installed as released (scripts/lib/pywheel.sh).
VERSION=46.0.0
TARBALL=https://files.pythonhosted.org/packages/1c/a0/9af6a819d1d44fc3c47ec98c0242523cd234fc495700a797a0429ead7ee4/cantools-46.0.0-py3-none-any.whl
SHA256=2eba8f8f6c10f63b74f5efb8c94ec544470d8618f3493593a53b17fd632038c5
DEPS="python3 python3-bitstruct python3-can python3-textparser python3-argparse-addons python3-crccheck"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-bitstruct python3-can python3-textparser python3-argparse-addons python3-crccheck"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts $SRCROOT/*.whl; }
