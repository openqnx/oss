# griffelib (module griffe): extracts the API of Python packages by static
# analysis or inspection -- modules, classes, functions, signatures,
# docstrings (Google, NumPy, Sphinx) -- and finds breaking changes between
# versions. The library part of griffe, without its command.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.5.0
TARBALL=https://files.pythonhosted.org/packages/ca/32/3d23054a0c8d96fec75a3dfb5a9c3483ba227d9a3fc757b84afc2b6cc443/griffelib-2.5.0-py3-none-any.whl
SHA256=585fde796d3766998962a7cf9b7f8c4764087b54d53d40a1100611456552c1c8
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
