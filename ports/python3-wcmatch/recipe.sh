# wcmatch: wildcard file name matching -- fnmatch, glob and pathlib
# replacements with extended (bash extglob) patterns, brace expansion
# (bracex), globstar (**), negation and a directory walker (WcMatch).
# deepagents' glob tool uses it.
# wcmatch 13.0.2 asks for bracex >= 3.4; ports/python3-bracex is 3.3, which
# already has everything wcmatch calls (iexpand(..., return_empty=) and
# ExpansionLimitException): checked by the test.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=13.0.2
TARBALL=https://files.pythonhosted.org/packages/53/7c/f87a69260483dc5a871cc95fbd2f07feb0e65ece3901d2daf2c9a88e882c/wcmatch-13.0.2-py3-none-any.whl
SHA256=e1ec0c2dd63ac766fdc8cedcc20786cb76593bdb7f6051665e756a07ef6d5cf9
DEPS="python3 python3-bracex"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-bracex"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
