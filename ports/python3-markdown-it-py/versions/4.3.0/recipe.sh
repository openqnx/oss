# markdown-it-py: a CommonMark-compliant Markdown parser (a port of
# markdown-it) with a token stream, plugins and an HTML renderer, and the
# markdown-it command. Used by rich.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.3.0
TARBALL=https://files.pythonhosted.org/packages/c9/31/5f0ac2f1a1c67423c995c731a11cd4ad05d081a2be969d74f868bdb9cc70/markdown_it_py-4.3.0-py3-none-any.whl
SHA256=7aa1511a46c39138de78d9eba92ce47e63124d8003fc98b3a351909e04239efa
DEPS="python3 python3-mdurl"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-mdurl"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
