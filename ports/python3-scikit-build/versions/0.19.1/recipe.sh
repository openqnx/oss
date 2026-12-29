# scikit-build: the setuptools wrapper that builds a Python package's
# C/C++/Fortran/Cython extensions with CMake -- skbuild.setup() in a
# package's setup.py runs CMake (configure, build, install into a private
# directory) and hands the results to setuptools; it also ships the CMake
# modules such projects use (FindPythonExtensions, UseCython, FindNumPy,
# ...).
# 0.19.1 is the last release of this "classic" implementation, which the
# setup.py files written for it need. scikit-build 1.0 is a different
# thing: a thin layer over scikit-build-core (ports/python3-scikit-build-core).
# Pure Python. Built from the source distribution (hatchling with the
# hatch-vcs and hatch-fancy-pypi-readme plugins, installed into the build's
# own host environment), which takes the patch. Patch 0001: QNX is a
# platform scikit-build knows.
# At run time it imports distutils, which Python 3.12 and later take from
# setuptools.
VERSION=0.19.1
TARBALL=https://files.pythonhosted.org/packages/c7/ce/8ec52888f74a3e849a56bfe0a6d48d93646ac95ad4ff22915639a4393ea6/scikit_build-0.19.1.tar.gz
SHA256=b9a8d07fca2d5d10d93220bc57a685161d72af1fc76285d55c564ddaa862e584
DEPS="python3 python3-distro python3-packaging python3-setuptools python3-wheel"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-distro python3-packaging python3-setuptools python3-wheel"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv hatchling hatch-vcs hatch-fancy-pypi-readme; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
