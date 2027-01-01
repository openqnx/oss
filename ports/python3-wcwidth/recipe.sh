# wcwidth: the number of terminal columns a Unicode character or string
# takes (East Asian wide, zero-width combining and control characters,
# emoji), from its own Unicode tables -- not from the C library, whose
# wcwidth() on QNX knows no non-ASCII widths. Needed by prompt_toolkit.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.9.7
TARBALL=https://files.pythonhosted.org/packages/33/e5/74c041fe5fb7f3fa4bce933cafd4a952d7c13f8d64d373d3257579ac6baf/wcwidth-0.9.7-py3-none-any.whl
SHA256=356889beb7130574ee3c3aa84a863cd9b2de1a7d166c40a9c106165ff9b661b4
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
