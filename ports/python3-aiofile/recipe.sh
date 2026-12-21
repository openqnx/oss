# aiofile: asynchronous file operations (read, write, line iteration) on
# caio's file I/O contexts.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.14.0
TARBALL=https://files.pythonhosted.org/packages/ea/73/b5d7be849e1ab0abe43a3f6cf6bcc962b9089173bda24de7a2ee1c5a31f4/aiofile-3.14.0-py3-none-any.whl
SHA256=24e86426f7717000016a99635561a7c2c010ec4ff8effdaf3a3b3f5ed3a01326
DEPS="python3 python3-caio"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-caio"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
