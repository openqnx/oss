# fonttools: read, write and manipulate font files (TrueType, OpenType, WOFF).
# The platform-independent wheel: the optional Cython accelerators (cu2qu,
# qu2cu, the feaLib lexer) fall back to their pure-Python implementations.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.69.1
TARBALL=https://files.pythonhosted.org/packages/43/ef/3575cacafe63d7d78b639e815bb3637cd0a66c6365efc5aed636a92cdb12/fonttools-4.69.1-py3-none-any.whl
SHA256=20e9dfac71694d9eeae48bb53c877bdf43b914794d69a769940728a1929cc835
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ files, scripts, headers) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data; }
