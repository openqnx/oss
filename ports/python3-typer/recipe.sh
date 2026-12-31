# Typer: build command-line programs from Python functions and their type
# hints (arguments, options, help text, shell completion), with rich for
# its output. It carries its own copy of click (typer/_click), so the click
# package is not needed. transformers' "transformers" command is written with it.
# Its console script "typer" (run a script's Typer app, write its docs) is
# written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.32.0
TARBALL=https://files.pythonhosted.org/packages/1d/88/8ed2c43b269f78ad0bc7537d2ec65492f71fafae2b1569a040895e5a626a/typer-0.32.0-py3-none-any.whl
SHA256=25b1bb0fc2be6150c178fbb2a81af132e661b0778869a565160aa6224c132105
# Requires-Dist: pydantic, shellingham, rich, annotated-doc (colorama only on Windows).
DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
