# ipython_pygments_lexers: Pygments lexers for IPython code (magics,
# !shell, ?help) and IPython console sessions and tracebacks, registered
# with Pygments as "ipython3", "ipython3console" and "ipythontb".
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.2.0
TARBALL=https://files.pythonhosted.org/packages/af/01/dcd28874ec2754588980cba7d957322b08e1ce916373353fa9a41433a979/ipython_pygments_lexers-1.2.0-py3-none-any.whl
SHA256=6e3bff09c54a4f39050fcf99b4da5e07442831ba14cd1d1537728adf5222ad1f
DEPS="python3 python3-pygments"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pygments"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
