# uncalled_for: async dependency injection for Python functions --
# dependencies declared as parameter defaults, resolved (and cleaned up)
# when the function is called. Used by FastMCP.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.6.4
TARBALL=https://files.pythonhosted.org/packages/eb/cd/e1ebea64d24b2a487d1d5954299814be0385cea4b8bd8ac8da2fb086a7b5/uncalled_for-0.6.4-py3-none-any.whl
SHA256=41967c9b51d67f50e98331fe137fe4d7d6143498c0da666c4b76e1f1a90fdcd4
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
