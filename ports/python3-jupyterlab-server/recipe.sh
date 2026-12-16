# jupyterlab-server: the server part of JupyterLab-like applications --
# settings, workspaces, themes, translations and the listings API.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.29.0
TARBALL=https://files.pythonhosted.org/packages/c9/bd/56c061ae28d90a062c6155a9a4932a2ecb6afb075674507344f2d1921be2/jupyterlab_server-2.29.0-py3-none-any.whl
SHA256=d2d164e8bc14340afc1dfcc6bddfb31165800af41d94cbf6cae29d1ad96eb993
DEPS="python3 python3-babel python3-jinja2 python3-json5 python3-jsonschema python3-jupyter-server python3-packaging python3-requests"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-babel python3-jinja2 python3-json5 python3-jsonschema python3-jupyter-server python3-packaging python3-requests"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
