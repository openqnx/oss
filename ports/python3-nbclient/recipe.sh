# nbclient: runs every cell of a notebook in a kernel and stores the
# outputs (what nbconvert --execute and jupyter execute do).
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.11.0
TARBALL=https://files.pythonhosted.org/packages/36/c9/94d73e5a01c5b926c3fa2496e97d7a8dc28ed5a77c0b2ed712f1a62e6694/nbclient-0.11.0-py3-none-any.whl
SHA256=ef7fa0d59d6e1d41103933d8a445a18d5de860ca6b613b87b8574accdb3c2895
DEPS="python3 python3-jupyter-client python3-jupyter-core python3-nbformat python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jupyter-client python3-jupyter-core python3-nbformat python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
