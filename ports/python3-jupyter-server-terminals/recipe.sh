# jupyter-server-terminals: terminals in Jupyter Server (/api/terminals
# and their websockets) on terminado. Its server extension switch goes where
# pip puts it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.5.4
TARBALL=https://files.pythonhosted.org/packages/d1/2d/6674563f71c6320841fc300911a55143925112a72a883e2ca71fba4c618d/jupyter_server_terminals-0.5.4-py3-none-any.whl
SHA256=55be353fc74a80bc7f3b20e6be50a55a61cd525626f578dcb66a5708e2007d14
DEPS="python3 python3-terminado"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-terminado"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data; }
