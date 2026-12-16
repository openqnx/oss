# docstring_parser: parses Python docstrings in reST, Google, Numpydoc and
# Epydoc style into a common structure (description, parameters, returns,
# raises) and composes them back. Used by the Anthropic SDK and cyclopts.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.18.0
TARBALL=https://files.pythonhosted.org/packages/a7/5f/ed01f9a3cdffbd5a008556fc7b2a08ddb1cc6ace7effa7340604b1d16699/docstring_parser-0.18.0-py3-none-any.whl
SHA256=b3fcbed555c47d8479be0796ef7e19c2670d428d72e96da63f3a40122860374b
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
