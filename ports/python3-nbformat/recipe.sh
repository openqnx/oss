# nbformat: the Jupyter notebook format -- read, write, create, upgrade
# and validate notebooks (JSON schema, through fastjsonschema or jsonschema).
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.11.1
TARBALL=https://files.pythonhosted.org/packages/1a/69/ee613f74085ca7103f79cd08d579c4f3177d1d26e5d3d9528d2d6536a707/nbformat-5.11.1-py3-none-any.whl
SHA256=cc6698fa75f4fab8755ead786317815f13a6fee3b53311c0abb1a8b51d52f7ec
DEPS="python3 python3-fastjsonschema python3-jsonschema python3-jupyter-core python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-fastjsonschema python3-jsonschema python3-jupyter-core python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
