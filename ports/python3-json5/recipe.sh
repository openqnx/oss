# json5: reads and writes JSON5 (comments, trailing commas, unquoted keys).
# JupyterLab Server reads its settings with it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.18.0
TARBALL=https://files.pythonhosted.org/packages/84/7f/dd4154c3570276a08edbc60843c35d18fd97b2befbc8ae2cac51563b90da/json5-0.18.0-py3-none-any.whl
SHA256=7f79a2e2a37c4745dda5441f3b5fdee4eab6b127535a77878948921717c594ce
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
