# python-multipart: a streaming parser for multipart/form-data,
# application/x-www-form-urlencoded and octet-stream request bodies
# (Starlette's request.form() needs it). The module is python_multipart;
# the wheel also carries the old import name, "multipart", as a shim that
# warns and forwards to it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.0.34
TARBALL=https://files.pythonhosted.org/packages/f5/0e/090c52b122d8ec5fa37942c1410fea9cf04ce98bca0c84dde7f0aa11594d/python_multipart-0.0.34-py3-none-any.whl
SHA256=ebacd224bd686eee2f9aa1066a657affe07435a185834e05e5235e2e59173e91
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
