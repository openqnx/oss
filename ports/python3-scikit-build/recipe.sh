# scikit-build: skbuild.setup() for a package's setup.py -- the package's
# C/C++/Fortran/Cython extensions are built with CMake and the results are
# handed to setuptools; it also ships the CMake modules such projects use
# (FindPythonExtensions, UseCython, FindNumPy, FindF2PY, ...).
# From 1.0 on this is a thin layer over scikit-build-core
# (ports/python3-scikit-build-core): skbuild.setup() is the setup() of
# scikit-build-core's setuptools plugin, the CMake modules are offered
# through the "cmake.module" entry point, and of the classic modules only
# what setup.py files commonly use is kept (skbuild.constants:
# skbuild_plat_name, CMAKE_INSTALL_DIR; skbuild.cmaker: get_cmake_version;
# skbuild.exceptions: SKBuildError). The platform table of the classic
# implementation is gone, and with it the QNX patch 0.19.1 needed.
# Pure Python. Built from the source distribution (hatchling with the
# hatch-vcs and hatch-fancy-pypi-readme plugins, installed into the build's
# own host environment).
VERSION=1.0.1
TARBALL=https://files.pythonhosted.org/packages/7b/d0/dda9a59a5c01258d52830b0012b491fa591b98c9103865c0eab14b57e39c/scikit_build-1.0.1.tar.gz
SHA256=5c89d4ee1ee66af27b4a97b1abc302e773923d2e2ff44287074135d3e617e438
DEPS="python3 python3-scikit-build-core python3-setuptools"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-scikit-build-core python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv hatchling hatch-vcs hatch-fancy-pypi-readme; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
