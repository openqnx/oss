# send2trash: moves files to the trash instead of deleting them; on QNX
# the freedesktop.org trash in the home directory (~/.local/share/Trash), as
# on Linux. Jupyter Server deletes files with it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.3.0
TARBALL=https://files.pythonhosted.org/packages/7b/ff/e3911c1b6f1c338c1dd05bbb3f07352348f1ab827fac0212545c5c706794/send2trash-2.3.0-py3-none-any.whl
SHA256=e1048b679d2b6994e2fa5fcb731d619a5215613a20503d2506889e3502ff4504
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
