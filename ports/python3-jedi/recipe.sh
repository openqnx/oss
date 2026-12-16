# jedi: static analysis for Python -- completions, goto definition,
# references, signatures, type inference and refactoring (rename), on the
# source with parso. IPython's completer uses it. jedi carries typeshed
# stubs for the standard library.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.20.2
TARBALL=https://files.pythonhosted.org/packages/23/e3/9128c281649c71379718df4f3bf56ab9963a328a51ced875182047fb3e92/jedi-0.20.2-py2.py3-none-any.whl
SHA256=cd9f187fc3e25f7ebe0f512b436369db1f9d8b7c242a0b23159a7c0fd012fb1b
DEPS="python3 python3-parso"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-parso"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
