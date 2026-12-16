# notebook: Jupyter Notebook 7, the document-centric web interface built
# on JupyterLab components and Jupyter Server. Its front end, server extension
# switch, .desktop file and icon are in the wheel's .data (installed where pip
# puts them).
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=7.6.6
TARBALL=https://files.pythonhosted.org/packages/fc/0f/08e3c64ef2f2a27d6d8956e792b5c2f1c94311553785f445ad31e9878bcb/notebook-7.6.6-py3-none-any.whl
SHA256=24af37c424a6591741f2859ce2f0a7a3bbbdde17dc9ec6f4a73cf5c26fcaa1e7
DEPS="python3 python3-jupyter-builder python3-jupyter-server python3-jupyterlab python3-jupyterlab-server python3-notebook-shim python3-tornado"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jupyter-builder python3-jupyter-server python3-jupyterlab python3-jupyterlab-server python3-notebook-shim python3-tornado"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data && qnx_py_scripts "$SRCROOT"/*.whl; }
