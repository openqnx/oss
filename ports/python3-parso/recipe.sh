# parso: a Python parser that keeps every token and recovers from syntax
# errors -- the tree reproduces the source exactly (get_code()), positions,
# prefixes, a normalizer and error finder for several grammar versions.
# Used by jedi.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.8.8
TARBALL=https://files.pythonhosted.org/packages/3f/fc/0a927d03596f10033d4c46170e06428475e2c805dcd374c1ddb605c561cf/parso-0.8.8-py2.py3-none-any.whl
SHA256=240c5454e1bd2bcde472260640c1bd2ca64ca208f9e774296275fe9ee231b98c
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
