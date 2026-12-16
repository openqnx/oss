# h5py: the Pythonic interface to HDF5 -- File, Group and Dataset objects
# with NumPy slicing, attributes, chunking, compression filters (gzip,
# lzf, szip through the library, shuffle, fletcher32), resizable and
# virtual datasets, soft/external links, references, string and compound
# types, and the low-level h5py.h5* API. Built on ports/hdf5 (libhdf5,
# libhdf5_hl) and numpy.
# Cython modules compiled as a setuptools C extension, cross compiled like
# netifaces (scripts/lib/pywheel.sh):
# - setup.py would load libhdf5 to ask its version and whether it has the
#   ROS3 and direct VFDs: a QNX library cannot be loaded here, so the
#   answers are given (HDF5_VERSION from ports/hdf5; ROS3 and the direct
#   VFD are not built there).
# - HDF5_INCLUDEDIR only, with the library directory in LDFLAGS: setup.py
#   makes every library directory it is given an RPATH too, which would
#   put this build machine's staging path into the modules.
# - numpy's C headers are the target's staged ones, ahead of the build
#   machine's numpy that Cython and setup.py import (the same release as
#   ports/numpy).
VERSION=3.16.0
TARBALL=https://files.pythonhosted.org/packages/db/33/acd0ce6863b6c0d7735007df01815403f5589a21ff8c2e1ee2587a38f548/h5py-3.16.0.tar.gz
SHA256=a0dbaad796840ccaa67a4c144a0d0c8080073c34c76d5a6941d6818678ef2738
DEPS="python3 hdf5 numpy"
# The modules link libhdf5 and libhdf5_hl; numpy is imported.
RUNTIME_DEPS="python3 hdf5 numpy"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
_np_version() { sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh"; }
_hdf5_version() { sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/hdf5/recipe.sh"; }
do_fetch() { qnx_py_fetch_sdist; }
do_configure() {
  qnx_py_venv "setuptools>=77.0.1" "Cython>=3.0.0,<4" "numpy==$(_np_version)" "packaging>=23.0" "pkgconfig>=1.5.5" || return 1
  [ -d "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" ] || { echo "staged numpy headers missing"; return 1; }
}
do_build() {
  local np="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include"
  rm -rf "$S/build"
  HDF5_INCLUDEDIR="$STAGE$PREFIX/include" HDF5_VERSION="$(_hdf5_version)" H5PY_ROS3=0 H5PY_DIRECT_VFD=0 \
  CFLAGS="-O2 -D_QNX_SOURCE -I$np -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
# No RPATH into the build machine's directories.
do_install() {
  local f
  qnx_py_install || return 1
  for f in "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/h5py"/*.so; do
    ! ${QNX_HOST}/usr/bin/nto${QNX_CPU}-readelf -d "$f" | grep -q 'R.*PATH' || { echo "RPATH in $f"; return 1; }
  done
}
