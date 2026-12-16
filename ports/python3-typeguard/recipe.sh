# typeguard: run-time type checking.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.7.0
TARBALL=https://files.pythonhosted.org/packages/d3/1e/c766744774d5cdf7733f183b52941ca80e201e9f523900aceb00d832bdb1/typeguard-4.7.0-py3-none-any.whl
SHA256=18464521f97ed12123218be0feaa0ede5ec4e55c09ee30ebe3ada7b2266d5674
DEPS="python3 python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
