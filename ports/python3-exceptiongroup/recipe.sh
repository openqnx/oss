# exceptiongroup: the backport of PEP 654 exception groups. On Python 3.11
# and later the built-in ExceptionGroup is used, and the package adds
# catch() and suppress() helpers; FastMCP names it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.3.2
TARBALL=https://files.pythonhosted.org/packages/a0/7d/0fb19ccdf794c448141461180d5992c50402f69f8515a801bfac7ad65f45/exceptiongroup-1.3.2-py3-none-any.whl
SHA256=41c6a70dfec22050d3d8b43386b059a4dc0bca3f3d40a40971cb206fff1785af
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
