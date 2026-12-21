# docutils: Python documentation utilities.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.23.2
TARBALL=https://files.pythonhosted.org/packages/47/c2/147f3302953496a8cd6e4ae53f51b8d1633e684f3bf2f298507a7e9cf5eb/docutils-0.23.2-py3-none-any.whl
SHA256=6a1fd7a2f948c0f79c004e7667a1e33a7bd201c3eacdcdede797bf5d5ac23d57
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
