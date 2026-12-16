# jupyter-client: the Jupyter protocol client and kernel management --
# kernel specs, starting and stopping kernels, the blocking and async
# clients over ZeroMQ, connection files and message signing.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=8.10.0
TARBALL=https://files.pythonhosted.org/packages/0f/88/7c548de1f6c2ade7c931a3282da73f9274fa6a1531091be682f89c85efb9/jupyter_client-8.10.0-py3-none-any.whl
SHA256=5f73f24f22fa25192cfff6b23c051932a2473a797b05734aff495b392103e14e
DEPS="python3 python3-dateutil python3-jupyter-core python3-pyzmq python3-tornado python3-traitlets python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-dateutil python3-jupyter-core python3-pyzmq python3-tornado python3-traitlets python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
