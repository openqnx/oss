# pyarrow: the Python library of Apache Arrow -- arrays, tables and record
# batches with zero-copy NumPy views, the IPC and Feather formats, compute
# functions, CSV and JSON readers, Parquet files (pyarrow.parquet, with
# encryption), datasets and the Acero engine. pandas, polars-style tools
# and DuckDB exchange data through it.
# Built from the Arrow release tarball (python/), the same one the arrow
# component is built from, against that component's libraries: the
# integrations follow what it was built with (no S3, GCS, Azure, HDFS,
# Flight, Gandiva, ORC, Substrait, CUDA).
# The Cython modules are compiled for the QNX target by scikit-build-core;
# Cython runs on the build machine, in the build venv.
VERSION=27.0.0
TARBALL=https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz
SHA256=ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e
SUBDIR=python
DEPS="python3 numpy arrow"
RUNTIME_DEPS="python3 numpy arrow"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# In the Arrow repository python/cmake_modules is a symbolic link to
# cpp/cmake_modules; the release tarball has a copy of the directory instead,
# which patches/0001 does not reach. The link is put back, so that there is
# one, patched, set of CMake modules.
do_patch() {
  rm -rf "$SRCROOT/python/cmake_modules" &&
    ln -s ../cpp/cmake_modules "$SRCROOT/python/cmake_modules" &&
    grep -q QCC "$SRCROOT/python/cmake_modules/SetupCxxFlags.cmake"
}
# libcst (a build requirement) only fills in the docstrings of the type
# stubs, which this release does not install: it is left out, and the wheel
# is built with --skip-dependency-check.
do_configure() {
  qnx_py_venv "scikit-build-core>=1.0" "cython>=3.1" "numpy>=2.0" "setuptools_scm[toml]>=8" packaging || return 1
  [ -f "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include/numpy/arrayobject.h" ] || { echo "target numpy headers missing"; return 1; }
  [ -f "$STAGE$PREFIX/lib/cmake/Arrow/ArrowConfig.cmake" ] || { echo "no staged Arrow C++: build the arrow component first"; return 1; }
}
# The version comes from setuptools_scm, which asks Git; a release tarball
# has none, so it is given. CMake is pointed at the QNX toolchain, the
# target's Python headers and the target numpy's headers (FindPython would
# otherwise take the build machine's and name the modules with its SOABI).
# Arrow C++ is found through its CMake package in the staging tree.
do_build() {
  printf "version = '%s'\n__version__ = '%s'\n" "$VERSION" "$VERSION" > "$S/pyarrow/_generated_version.py" || return 1
  SETUPTOOLS_SCM_PRETEND_VERSION="$VERSION" SETUPTOOLS_SCM_PRETEND_VERSION_FOR_PYARROW="$VERSION" \
  qnx_py_wheel --skip-dependency-check -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python3_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python3_NumPy_INCLUDE_DIR="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" \
    -Ccmake.define.Python3_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.Python_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release \
    -Ccmake.define.ARROW_USE_CCACHE=OFF \
    -Ccmake.define.PYARROW_BUNDLE_ARROW_CPP=OFF
}
# The wheel has libarrow_python (the C++ part the modules share) inside the
# pyarrow package, where the modules find it through the run path $ORIGIN.
# QNX's loader does not expand $ORIGIN (patches/0002): the libraries go to
# the library directory, next to libarrow, with their version links (a
# wheel holds copies instead of links).
do_install() {
  qnx_py_install || return 1
  local pa="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/pyarrow" lib="$STAGE$PREFIX/lib" l full so
  ls "$pa"/lib.cpython-*.so >/dev/null || return 1
  mkdir -p "$lib"
  for l in libarrow_python libarrow_python_parquet_encryption; do
    full=$(cd "$pa" && ls $l.so.*.*.* 2>/dev/null | head -1)
    [ -n "$full" ] || { echo "no $l.so.<version> in the wheel"; return 1; }
    so=${full%.*.*}
    rm -f "$lib/$full" "$lib/$so" "$lib/$l.so"
    mv "$pa/$full" "$lib/$full" && chmod 755 "$lib/$full" || return 1
    rm -f "$pa/$so" "$pa/$l.so"
    ln -s "$full" "$lib/$so" && ln -s "$so" "$lib/$l.so" || return 1
  done
}
