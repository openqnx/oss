# distlib: distribution utilities.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.4.5
TARBALL=https://files.pythonhosted.org/packages/1d/d5/c1a09b870fda9602ec8fd697dbf9db64c326221326739df18e40dc3c8e25/distlib-0.4.5-py2.py3-none-any.whl
SHA256=5ecb9de421959c555a9c322614685c4584c5875030047663ae54042ffca80a61
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
