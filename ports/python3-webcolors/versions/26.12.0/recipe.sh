# webcolors: HTML/CSS color names and values (names, hex, rgb,
# percentages). A jsonschema format checker (jupyter-events).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=26.12.0
TARBALL=https://files.pythonhosted.org/packages/c7/d9/b46dcbf5e267c194ed17e37cca85a67ff6cdaf5e885a403293376e8d4ab8/webcolors-26.12.0-py3-none-any.whl
SHA256=dfc3030135848330f096f3a126b0666aa3cb25ba7c2cbd65a49e58f5f76eb3ea
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
