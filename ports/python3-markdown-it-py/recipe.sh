# markdown-it-py: a CommonMark-compliant Markdown parser (a port of
# markdown-it) with a token stream, plugins and an HTML renderer, and the
# markdown-it command. Used by rich.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.4.0
TARBALL=https://files.pythonhosted.org/packages/18/9e/fe8e0e95757f448e97099819bdfcd0efeea28b85abb4944c13fa9165fe16/markdown_it_py-4.4.0-py3-none-any.whl
SHA256=54aabf22be5c222fb6267aa11bed4c616658c7cee1ba0dc9bd87a1e3258395ad
DEPS="python3 python3-mdurl"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-mdurl"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
