# cantools: CAN database tools -- reads and writes DBC, KCD, SYM, ARXML and
# CDD files, encodes and decodes messages by their signals, and the
# `cantools` command (decode, monitor, dump, convert, generate C source,
# plot). With python3-can: tester and monitor on a bus (on QNX the socketcan
# interface on qnx-socketcan's buses). Pure Python: the published wheel is
# installed as released (scripts/lib/pywheel.sh).
VERSION=45.3.1
TARBALL=https://files.pythonhosted.org/packages/02/e4/032a8a71b8c5231bb3e9e0780a326d0115ea5c88d2828fcf509d86902c65/cantools-45.3.1-py3-none-any.whl
SHA256=c71a67e9eef2b0a5e400173bc3d423d91c315520bde6e5b73718482c51663d2a
DEPS="python3 python3-bitstruct python3-can python3-textparser python3-argparse-addons python3-crccheck"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-bitstruct python3-can python3-textparser python3-argparse-addons python3-crccheck"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts $SRCROOT/*.whl; }
