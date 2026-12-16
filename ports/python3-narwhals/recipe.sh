# narwhals: a lightweight compatibility layer between dataframe libraries
# (pandas, Polars, PyArrow and others) with a Polars-like API; no hard
# dependencies, it works with whichever library is installed. Used by
# scikit-learn.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.31.0
TARBALL=https://files.pythonhosted.org/packages/c5/2f/297c88698964b0d8453bd95848228729418334c2754fdeecb0f1de3a4e44/narwhals-2.31.0-py3-none-any.whl
SHA256=0c24d825592f8dee23e9fc869d7a129456481f6e7708def3091d04f68efafde6
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
