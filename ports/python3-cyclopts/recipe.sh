# cyclopts: command-line interfaces from type hints and docstrings
# (docstring-parser), with subcommands, validation, environment variables
# and config files, help pages rendered by rich (reStructuredText through
# rich-rst). FastMCP's command is built with it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.11.0
TARBALL=https://files.pythonhosted.org/packages/5f/37/d7ac7f87795cc2545b5c84b02cba1293128211b0ac503fdf318aea1e44a8/cyclopts-5.11.0-py3-none-any.whl
SHA256=0437fe145414a36715b3583862e5c9ffa9dce4a18e0e5560ab82ce87b50d519a
DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
