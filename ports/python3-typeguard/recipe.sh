# typeguard: run-time type checking.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.8.0
TARBALL=https://files.pythonhosted.org/packages/7e/d0/f174c610cd2b4135a126c4060dbbf690cac5030217c89f37e7aeb97d7c1c/typeguard-4.8.0-py3-none-any.whl
SHA256=a3303c48f35c0b53724ecff4135462c44f752500149b98b10a6ae20bfe0369a1
DEPS="python3 python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
