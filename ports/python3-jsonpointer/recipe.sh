# jsonpointer: JSON Pointers (RFC 6901) -- resolve and set values. A
# jsonschema format checker (jupyter-events). Its jsonpointer script is in
# the wheel's .data/scripts (installed into bin/ like pip does).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.13
TARBALL=https://files.pythonhosted.org/packages/da/ff/e7a00ac6c2b2d9dbbe6726e3fa8ceedb3c06a6a02eb2861f920bf6258651/jsonpointer-3.13-py3-none-any.whl
SHA256=692647a7b826f64d834c113338178b1f30517ca186f1bc784dbdb69c81d0ad52
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data; }
