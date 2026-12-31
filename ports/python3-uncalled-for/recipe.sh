# uncalled_for: async dependency injection for Python functions --
# dependencies declared as parameter defaults, resolved (and cleaned up)
# when the function is called. Used by FastMCP.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.8.0
TARBALL=https://files.pythonhosted.org/packages/47/8e/e8e7d8b10bce8c53da38a29fd799d3929a6c3e195e257fb4426d5bc410cf/uncalled_for-0.8.0-py3-none-any.whl
SHA256=fa6d8c4d1a0c5982c8dc800be68ff24b0ee3be086abd9884f19fb36c17466c50
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
