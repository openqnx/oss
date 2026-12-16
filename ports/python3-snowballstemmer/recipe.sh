# snowballstemmer: Snowball stemming algorithms for many languages, in
# pure Python (pydocstyle's imperative-mood check).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.2.1
TARBALL=https://files.pythonhosted.org/packages/c6/1b/9a7e232c5b4b9bfb260c9967c6439417cc7ce34e1b2fd5220ae54d4f63c1/snowballstemmer-3.2.1-py3-none-any.whl
SHA256=694eb9753e14fb8ad77297fe440605711166191bdffe332027a36c58b5085d78
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
