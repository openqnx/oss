# joblib: parallel loops (Parallel/delayed), on-disk memoisation (Memory)
# and fast persistence of large objects (dump/load). The process pool
# (loky) is bundled in joblib.externals; the thread backend needs nothing
# else.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.6.0
TARBALL=https://files.pythonhosted.org/packages/18/53/84099323c2ec4be98d935f63c033ac4151ee83836ca1050ede3b3aadf155/joblib-1.6.0-py3-none-any.whl
SHA256=3dbbf9f6e4b592a2357b854608e980fe6390d131d7a82f011a377ef2ebef7aba
DEPS="python3 python3-cloudpickle"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-cloudpickle"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
