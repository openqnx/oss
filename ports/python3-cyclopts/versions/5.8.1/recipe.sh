# cyclopts: command-line interfaces from type hints and docstrings
# (docstring-parser), with subcommands, validation, environment variables
# and config files, help pages rendered by rich (reStructuredText through
# rich-rst). FastMCP's command is built with it.
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.8.1
TARBALL=https://files.pythonhosted.org/packages/9d/dc/dd0cba31b9dd3e28321152bb5099ee33b3c45aded4ae10f4a8318b306ed7/cyclopts-5.8.1-py3-none-any.whl
SHA256=04fc8b9c62d0972a484dda2c0d185fec7bc3130cc499e13384019ab4c705b402
DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
