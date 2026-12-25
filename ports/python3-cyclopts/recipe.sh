# cyclopts: command-line interfaces from type hints and docstrings
# (docstring-parser), with subcommands, validation, environment variables
# and config files, help pages rendered by rich (reStructuredText through
# rich-rst). FastMCP's command is built with it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.9.0
TARBALL=https://files.pythonhosted.org/packages/a2/0e/75ecb4581c45adcec138a5a7e34e39f71c400e002d0d2af01ba25aa77838/cyclopts-5.9.0-py3-none-any.whl
SHA256=93ffd06566f431fa1bb2b7f1f67f2cc9177b3f41878aa03c857696324acf0a3f
DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
