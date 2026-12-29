# python-dotenv: reads key-value pairs from .env files into the
# environment or a dict, with quoting, multi-line values and ${VAR}
# expansion, and edits them (set_key/unset_key). The dotenv command (its
# cli extra) uses click, which is a port here and is named below.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.2.5
TARBALL=https://files.pythonhosted.org/packages/d8/a4/fcf237989bf55cbec89815d0520bc804748ff216537b905b8bc1efa902b6/python_dotenv-1.2.5-py3-none-any.whl
SHA256=073c49d7fb901a4825ab4a42bb8c4b18e1a13b7b920344888a6f40dc1f9ae300
DEPS="python3 python3-click"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
