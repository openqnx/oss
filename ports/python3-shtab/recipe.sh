# shtab: writes shell completion scripts (bash, zsh, tcsh) from the options of
# a Python program's argparse parser (glances uses it).
VERSION=1.14.2
TARBALL=https://files.pythonhosted.org/packages/39/8e/2ca34b403f49f431178c26f6b8e23225e1cf3aa4584f6e7d5450dc4ea083/shtab-1.14.2-py3-none-any.whl
SHA256=05459b3dcfbae82b2d0ea18bf557e7547a3ac2f42e69d4ca6575ea2ae7383d6d
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
