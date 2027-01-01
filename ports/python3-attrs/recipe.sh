# attrs: classes without boilerplate.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=26.2.0
TARBALL=https://files.pythonhosted.org/packages/92/bc/6d77147126e7a81d55e070bd81afc89fdfaf515864afa20c1c63c4b9188b/attrs-26.2.0-py3-none-any.whl
SHA256=8ce5fc34601b12750c76ec11f80e940ae90a292b2f881d7f20a2a5a7a6a5f410
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
