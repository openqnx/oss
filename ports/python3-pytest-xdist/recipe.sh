# pytest-xdist: runs pytest tests in parallel worker processes (-n).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.9.0
TARBALL=https://files.pythonhosted.org/packages/65/9e/9993bf7c539a34201a31328348358bab41816f938a448eb59f25b31a2f73/pytest_xdist-3.9.0-py3-none-any.whl
SHA256=e382b84c0dbd00d6183b03ca2e10a1f39778e0fadc9f36a50096417bbb577186
DEPS="python3 python3-execnet python3-pytest"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-execnet python3-pytest"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
