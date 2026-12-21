# jupyter-builder: the JupyterLab extension builder (jupyter-builder,
# jlpm). JupyterLab and Notebook import it; building an extension needs
# Node.js, which is not part of this port.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.4.0
TARBALL=https://files.pythonhosted.org/packages/09/6b/387457a46899524d2fb8ed7f03972b2037b37c34746dc84e7a58d78e539d/jupyter_builder-1.4.0-py3-none-any.whl
SHA256=ccf76aec76d30e3d70c959364a5827efeb027997caa24056f9746cae05d22d8a
DEPS="python3 python3-jupyter-core python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jupyter-core python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
