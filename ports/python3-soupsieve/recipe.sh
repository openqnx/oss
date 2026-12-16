# soupsieve: CSS selectors for Beautiful Soup (select, match, filter).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.1.4
TARBALL=https://files.pythonhosted.org/packages/e6/50/3ff53ec2d16bac3a7b21def7c2773a32a5aebe45d01c6adf96b685cb6504/soupsieve-4.1.4-py3-none-any.whl
SHA256=03bbb16915c1e13a4746fdc84a97e5999888aae3208516604d7bfc786aba0aef
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
