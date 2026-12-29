# Typer: build command-line programs from Python functions and their type
# hints (arguments, options, help text, shell completion), with rich for
# its output. It carries its own copy of click (typer/_click), so the click
# package is not needed. transformers' "transformers" command is written with it.
# Its console script "typer" (run a script's Typer app, write its docs) is
# written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.30.1
TARBALL=https://files.pythonhosted.org/packages/8f/1a/2e6a4175e32b1761f722d58d0cabcf3120ba4b6f36d83600d93c67a299d8/typer-0.30.1-py3-none-any.whl
SHA256=598887a1a4367d0d2ff3d94006e35a60acd410a6911c63d1df4250e70391b0bd
# Requires-Dist: pydantic, shellingham, rich, annotated-doc (colorama only on Windows).
DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
