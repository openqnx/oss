# Typer: build command-line programs from Python functions and their type
# hints (arguments, options, help text, shell completion), with rich for
# its output. It carries its own copy of click (typer/_click), so the click
# package is not needed. transformers' "transformers" command is written with it.
# Its console script "typer" (run a script's Typer app, write its docs) is
# written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.29.5
TARBALL=https://files.pythonhosted.org/packages/0b/83/931bcfca2b987c78713060d24dcd017f39584588d0a6e0caafff037a4089/typer-0.29.5-py3-none-any.whl
SHA256=4faa8363dddaf3637e17aa3c172ae6d8e036da07cf8956d405e9acaff78d737b
# Requires-Dist: pydantic, shellingham, rich, annotated-doc (colorama only on Windows).
DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
