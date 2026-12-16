# terminado: terminals served over websockets by Tornado, on
# pseudo-terminals (ptyprocess). Jupyter Server's terminals use it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.19.0
TARBALL=https://files.pythonhosted.org/packages/5a/4f/feeca4e73d7b4493f8ba7dad936d0a7f66b6c818320aaa4b4bd66b2b5748/terminado-0.19.0-py3-none-any.whl
SHA256=ffaf84487b91737eb0a5e761786b6fdfba1d8f24f7b659c9a1d56bd31050882a
DEPS="python3 python3-ptyprocess python3-tornado"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-ptyprocess python3-tornado"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
