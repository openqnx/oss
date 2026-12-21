# jupyter-builder: the JupyterLab extension builder (jupyter-builder,
# jlpm). JupyterLab and Notebook import it; building an extension needs
# Node.js, which is not part of this port.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.3.1
TARBALL=https://files.pythonhosted.org/packages/01/ad/15231771ae8631f4ce56830fba6f9a4c36428e5818121e14f1587dc5b88a/jupyter_builder-1.3.1-py3-none-any.whl
SHA256=710eb748e5c95d0436ee6854f5e3817db56b6e9976a4c6a1fd155908c7d093f3
DEPS="python3 python3-jupyter-core python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jupyter-core python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
