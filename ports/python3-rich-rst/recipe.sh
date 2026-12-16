# rich-rst: renders reStructuredText with rich (headings, lists, tables,
# code blocks, admonitions). It carries a trimmed copy of docutils
# (rich_rst/_vendor/docutils, public domain and BSD-2-Clause), so docutils
# is not needed. Used by cyclopts.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.2.0
TARBALL=https://files.pythonhosted.org/packages/d1/4e/716b42bf066e180c1235783b46f095a5d871d05dca7006d2295aac29c491/rich_rst-2.2.0-py3-none-any.whl
SHA256=1ea1c43813dc4a8d86475fce27ffb74e0ada3d4656c9f8130ba2a59868055fe9
DEPS="python3 python3-pygments python3-rich"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pygments python3-rich"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
