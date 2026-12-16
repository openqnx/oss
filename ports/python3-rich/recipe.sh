# Rich: rich text and formatting in the terminal -- colour, styles,
# tables, progress bars, syntax highlighting (pygments), markdown
# (markdown-it-py), tracebacks, logging handler, and HTML/SVG export.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=15.0.0
TARBALL=https://files.pythonhosted.org/packages/82/3b/64d4899d73f91ba49a8c18a8ff3f0ea8f1c1d75481760df8c68ef5235bf5/rich-15.0.0-py3-none-any.whl
SHA256=33bd4ef74232fb73fe9279a257718407f169c09b78a87ad3d296f548e27de0bb
DEPS="python3 python3-markdown-it-py python3-pygments"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-markdown-it-py python3-pygments"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
