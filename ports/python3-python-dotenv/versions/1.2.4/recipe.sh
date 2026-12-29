# python-dotenv: reads key-value pairs from .env files into the
# environment or a dict, with quoting, multi-line values and ${VAR}
# expansion, and edits them (set_key/unset_key). The dotenv command (its
# cli extra) uses click, which is a port here and is named below.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.2.4
TARBALL=https://files.pythonhosted.org/packages/60/d1/38f3a3405989a89ac18390803e70c6ad7c7760da4f9b83cbeca0c44a0c72/python_dotenv-1.2.4-py3-none-any.whl
SHA256=42269a8a5b3fd54ffa6f3d84b18abed50064717576b4ecf03dc4a55d8aa04fdc
DEPS="python3 python3-click"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
