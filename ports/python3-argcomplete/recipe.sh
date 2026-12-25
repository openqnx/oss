# argcomplete: bash tab completion for argparse.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.9.3
TARBALL=https://files.pythonhosted.org/packages/9a/7a/e32fbe6c4ef02934fa1188035039d5bc9d5b8928c8e8d4f74ab78bd31e9c/argcomplete-3.9.3-py3-none-any.whl
SHA256=ef2964bcf8ec0b46015be696bf5fa2ad78e2f3b176163da58a0439f01a11cc3b
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
