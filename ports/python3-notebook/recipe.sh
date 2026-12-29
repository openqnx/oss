# notebook: Jupyter Notebook 7, the document-centric web interface built
# on JupyterLab components and Jupyter Server. Its front end, server extension
# switch, .desktop file and icon are in the wheel's .data (installed where pip
# puts them).
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=7.7.0
TARBALL=https://files.pythonhosted.org/packages/59/c0/636a0f46f50277e10042f0e20a73c6e05123ffd0782ac256b5d1a5fa7739/notebook-7.7.0-py3-none-any.whl
SHA256=57101923d0a2e5ab437b8debfecc4c9b5226e3b1b876c0fe7a35fc140e0043ef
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
