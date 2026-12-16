# beartype: a fast runtime type checker -- @beartype decorates functions
# and classes to check their annotations in O(1) per call, plus the
# is_bearable() and die_if_unbearable() door API and import hooks.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.23.1
TARBALL=https://files.pythonhosted.org/packages/1c/cb/2f6aa982e2860c1156830db3da7f823b71784ed7d533ca289ea9b6c6347a/beartype-0.23.1-py3-none-any.whl
SHA256=4461b4dc57e3fdd6c8a8464b22cf118002eea107c33e9fef651c69068ab3cce3
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
