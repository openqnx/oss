# rfc3987-syntax: the RFC 3987 IRI grammar as a Lark parser (IRIs and
# IRI references). A jsonschema format checker (jupyter-events).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.1.0
TARBALL=https://files.pythonhosted.org/packages/7e/71/44ce230e1b7fadd372515a97e32a83011f906ddded8d03e3c6aafbdedbb7/rfc3987_syntax-1.1.0-py3-none-any.whl
SHA256=6c3d97604e4c5ce9f714898e05401a0445a641cfa276432b0a648c80856f6a3f
DEPS="python3 python3-lark"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-lark"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
