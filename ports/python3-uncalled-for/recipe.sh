# uncalled_for: async dependency injection for Python functions --
# dependencies declared as parameter defaults, resolved (and cleaned up)
# when the function is called. Used by FastMCP.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.7.0
TARBALL=https://files.pythonhosted.org/packages/87/72/12d38c126874d030323bb747946348e0d6252ddc3155ee8c82ae9b61fc57/uncalled_for-0.7.0-py3-none-any.whl
SHA256=9fd20178d7b485c753b2ea72387e10c23256feefd852ac7e6474d53bd01d718d
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
