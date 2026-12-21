# python-multipart: a streaming parser for multipart/form-data,
# application/x-www-form-urlencoded and octet-stream request bodies
# (Starlette's request.form() needs it). The module is python_multipart;
# the wheel also carries the old import name, "multipart", as a shim that
# warns and forwards to it.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.0.37
TARBALL=https://files.pythonhosted.org/packages/ba/0c/7cac656d268ae5b1c7626759d5481e1235656c6dfd21db32d0c8cdd9f066/python_multipart-0.0.37-py3-none-any.whl
SHA256=d5b93904aa435d764f9fe8136daf870671aeaba51655be8c1112131bfe8369cd
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
