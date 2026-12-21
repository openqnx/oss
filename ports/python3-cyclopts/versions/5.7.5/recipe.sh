# cyclopts: command-line interfaces from type hints and docstrings
# (docstring-parser), with subcommands, validation, environment variables
# and config files, help pages rendered by rich (reStructuredText through
# rich-rst). FastMCP's command is built with it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.7.5
TARBALL=https://files.pythonhosted.org/packages/21/32/2901cbde7f1a8e1864edb4a13f76371e3fca8af6894d07bb5b6074d22ccb/cyclopts-5.7.5-py3-none-any.whl
SHA256=61bf2f1a548921909d1712eb969009bc7010e955933512be5d20ffca05d48dec
DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
