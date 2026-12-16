# python-soundfile: reads and writes sound files (WAV, FLAC, OGG, AIFF ...)
# as NumPy arrays through the ported libsndfile. Pure Python: cffi in ABI
# mode, the _soundfile module generated at build time from
# soundfile_build.py, built from the source distribution
# (scripts/lib/pywheel.sh). Patch 0001: the library is opened by its soname
# when ctypes.util.find_library() finds nothing, which it never does on QNX
# (no ldconfig, no compiler on the target).
VERSION=0.14.0
TARBALL=https://files.pythonhosted.org/packages/d2/db/949331952a6fb1c5b12e9de80fd08747966c2039d1a61db4764fbd3981c2/soundfile-0.14.0.tar.gz
SHA256=ba1c1a2d618bca5c406647c83b89f07cc8810fa506a50622a6993ba130c1de11
DEPS="python3 libsndfile python3-cffi numpy python3-typing-extensions"
# Python modules are imported, not linked; libsndfile is dlopen()ed.
RUNTIME_DEPS="python3 libsndfile python3-cffi numpy python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv cffi "setuptools>=77"; }
# setup.py names the wheel after the machine it is built on (a manylinux
# tag on a Linux build machine, for the wheels that bundle a libsndfile
# binary). PYSOUNDFILE_PLATFORM is its switch for building for another
# platform: any value it has no bundled library for gives the platform
# independent wheel.
do_build() { PYSOUNDFILE_PLATFORM=qnx qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
