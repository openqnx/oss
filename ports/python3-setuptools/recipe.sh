# setuptools (first ported at the version of the QNX Everywhere 8.0.4r1
# image). Since 82 it has no pkg_resources: python3-fs and vcstool, which
# imported it, carry patches that use importlib.metadata instead.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=84.2.1
TARBALL=https://files.pythonhosted.org/packages/ef/55/6dc6d6bb953bdfc52519a0059592c52b6e3b8ad51cf8256dffceb55b0610/setuptools-84.2.1-py3-none-any.whl
SHA256=ca140b45d5325a9478f880e351484f62fef15f336462e449ca0c03c873d589c2
DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
