# jupyterlab: the JupyterLab web application -- a server extension of
# Jupyter Server and its prebuilt front end (share/jupyter/lab: static
# JavaScript, schemas, themes), which the wheel's .data carries; installed
# where pip puts it, with the server extension switch, the .desktop file and
# the icon. Building or installing source extensions needs Node.js (not
# ported); prebuilt extensions work.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.6.7
TARBALL=https://files.pythonhosted.org/packages/d5/ee/3e7f0276e56285b948eade0fb4009299d9fc97e8fff657d4fd291b051df8/jupyterlab-4.6.7-py3-none-any.whl
SHA256=82e0cf5e5b6e84783712a72248439089f8405f3d78ccae02f3a4e38d63584af3
DEPS="python3 python3-async-lru python3-httpx python3-ipykernel python3-jinja2 python3-jupyter-builder python3-jupyter-core python3-jupyter-lsp python3-jupyter-server python3-jupyterlab-server python3-notebook-shim python3-packaging python3-tornado python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-async-lru python3-httpx python3-ipykernel python3-jinja2 python3-jupyter-builder python3-jupyter-core python3-jupyter-lsp python3-jupyter-server python3-jupyterlab-server python3-notebook-shim python3-packaging python3-tornado python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data && qnx_py_scripts "$SRCROOT"/*.whl; }
