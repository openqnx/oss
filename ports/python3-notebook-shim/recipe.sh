# notebook-shim: lets extensions written for the classic Notebook server
# run in Jupyter Server. Its server extension switch goes where pip puts it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.2.4
TARBALL=https://files.pythonhosted.org/packages/f9/33/bd5b9137445ea4b680023eb0469b2bb969d61303dedb2aac6560ff3d14a1/notebook_shim-0.2.4-py3-none-any.whl
SHA256=411a5be4e9dc882a074ccbcae671eda64cceb068767e9a3419096986560e1cef
DEPS="python3 python3-jupyter-server"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jupyter-server"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data; }
