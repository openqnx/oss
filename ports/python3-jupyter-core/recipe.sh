# jupyter-core: the jupyter command (which runs jupyter-<subcommand>),
# Jupyter's config, data and runtime directories and the base application.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.9.1
TARBALL=https://files.pythonhosted.org/packages/e7/e7/80988e32bf6f73919a113473a604f5a8f09094de312b9d52b79c2df7612b/jupyter_core-5.9.1-py3-none-any.whl
SHA256=ebf87fdc6073d142e114c72c9e29a9d7ca03fad818c5d300ce2adc1fb0743407
DEPS="python3 python3-platformdirs python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-platformdirs python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
