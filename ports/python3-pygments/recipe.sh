# Pygments: syntax highlighting for 500+ languages (pytest's output, docs tools).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.21.1
TARBALL=https://files.pythonhosted.org/packages/1e/69/7571ad1e4f4bc84a53d917d18e4cf0b75c2c71b2ee5baeb44637a91c47f6/pygments-2.21.1-py3-none-any.whl
SHA256=25abec17e464ad42ce80606a0f2f9d9097c59868e168ec41f28620c1d74f15e6
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
