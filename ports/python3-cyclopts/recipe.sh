# cyclopts: command-line interfaces from type hints and docstrings
# (docstring-parser), with subcommands, validation, environment variables
# and config files, help pages rendered by rich (reStructuredText through
# rich-rst). FastMCP's command is built with it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.10.0
TARBALL=https://files.pythonhosted.org/packages/95/59/9b46395cfac6e04b329064270f8673156691fb72d10302bb805b49a30db0/cyclopts-5.10.0-py3-none-any.whl
SHA256=7e9d2318ad4c2ed367ca7737d8ac92d05ddd5080bc91e72f296cfe0bd2d04587
DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
