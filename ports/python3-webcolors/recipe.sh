# webcolors: HTML/CSS color names and values (names, hex, rgb,
# percentages). A jsonschema format checker (jupyter-events).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=26.12.1
TARBALL=https://files.pythonhosted.org/packages/f7/23/5f3e4e80575f156b7a286e4309e9de0d2a70421e994d62a647856336368b/webcolors-26.12.1-py3-none-any.whl
SHA256=ebe6cfbd9bf586f2f5c5a8e6708655955292c71f55adbaaa22a200522fa0eab4
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
