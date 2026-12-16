# Werkzeug: the WSGI toolkit under Flask -- request and response objects,
# URL routing, HTTP header and cookie handling, a test client, password
# hashing and a development server. The reloader's watchdog backend is an
# optional extra and is not required (the stat reloader is built in).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.1.9
TARBALL=https://files.pythonhosted.org/packages/a1/38/df03f564f43cec2684823f3cccae1a652ee7face1cbaa76fb223096e64d7/werkzeug-3.1.9-py3-none-any.whl
SHA256=6392e50c78460ba618e5b21f08a71f59c99ce99cdc6cf6e3dd7e6ccca8754fab
DEPS="python3 python3-markupsafe"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-markupsafe"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
