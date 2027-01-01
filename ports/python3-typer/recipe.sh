# Typer: build command-line programs from Python functions and their type
# hints (arguments, options, help text, shell completion), with rich for
# its output. It carries its own copy of click (typer/_click), so the click
# package is not needed. transformers' "transformers" command is written with it.
# Its console script "typer" (run a script's Typer app, write its docs) is
# written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.35.0
TARBALL=https://files.pythonhosted.org/packages/44/b5/7049c6c34a47875a6d5860ed395a4750f1ca8bbacb9b95b9eb1cc184e236/typer-0.35.0-py3-none-any.whl
SHA256=4c7dfb45d9c21c77873d92bbe2f43d0f13d32a5ecfe4c4ba9fa54c287ecd640e
# Requires-Dist: pydantic, shellingham, rich, annotated-doc (colorama only on Windows).
DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
