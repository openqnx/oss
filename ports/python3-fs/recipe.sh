# PyFilesystem2: one API for files in memory, on disk, in archives
# (fs.memoryfs, fs.osfs, fs.tarfs, fs.zipfs, ...).
# Pure Python, built from the source distribution so the patch can be applied
# (see scripts/lib/pywheel.sh). patches/0001: "import fs" needed
# pkg_resources (namespace packages, opener entry points), which setuptools
# 82 removed; pkgutil and importlib.metadata do it now.
VERSION=2.4.16
TARBALL=https://files.pythonhosted.org/packages/5d/a9/af5bfd5a92592c16cdae5c04f68187a309be8a146b528eac3c6e30edbad2/fs-2.4.16.tar.gz
SHA256=ae97c7d51213f4b70b6a958292530289090de3a7e15841e108fbe144f069d313
DEPS="python3 python3-appdirs python3-setuptools python3-six"
# Python modules are imported, not linked: what they need is named here
# (setuptools: fs's metadata still requires it).
RUNTIME_DEPS="python3 python3-appdirs python3-setuptools python3-six"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
