# Cython: the Python-to-C compiler for extension modules. Built from the
# source distribution with its compiled modules (the compiler's scanner,
# parser and code generator, Cython.Runtime.refnanny, ...), cross compiled
# for the target's python3 (scripts/lib/pywheel.sh); the cython, cythonize
# and cygdb commands are written as launchers.
VERSION=3.3.2
TARBALL=https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz
SHA256=e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" qnx_py_wheel
}
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
