VERSION=4.14.0; GIT=https://github.com/opencv/opencv.git; REF=4.14.0
# cv2, OpenCV's Python bindings, for the ported python3 and numpy -- as a
# component of its own, so that the opencv component (the C++ libraries)
# does not come to depend on python3, numpy and openblas.
#
# OpenCV builds cv2 only as part of its own tree (its "standalone" mode for
# modules/python still needs the build directory of a full OpenCV build with
# the bindings generator run). So this recipe configures the same source
# tree with the configuration of ports/opencv -- read from that recipe, not
# copied -- plus the Python options, builds the one target opencv_python3
# (the libraries it links are compiled again in this build directory and
# stay there), and installs the "python" install component only: the cv2
# package in site-packages. The cv2 extension then needs libopencv_*.so.414
# by soname, which the opencv component provides.
#
# Same tree and patches as the opencv component (the VERSION/GIT/REF line
# above must be the one of ports/opencv/recipe.sh: qnxbuild takes a tree
# fetched for anything else for a stale one). Fetched here only when it is
# not there yet.
SRCROOT="$SRC_DIR/opencv"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  local p; for p in "$WS"/ports/opencv/patches/*.patch; do
    echo "-- patch (opencv) $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
DEPS="opencv python3 numpy"
# cv2 imports numpy when it is loaded; libopencv_* and libpython are found
# from the extension's DT_NEEDED.
RUNTIME_DEPS="python3 numpy"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV
do_configure() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" sp="lib/python$QNX_PYV/site-packages" ocv suffix py
  # The opencv component's version and CMake arguments, from its recipe.
  mapfile -t ocv < <( CMAKE_ARGS_EXTRA=(); source "$WS/ports/opencv/recipe.sh" >/dev/null 2>&1; printf '%s\n' "$VERSION" "${CMAKE_ARGS_EXTRA[@]}" )
  [ "${ocv[0]}" = "$VERSION" ] || { echo "ports/opencv builds ${ocv[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ -f "$STAGE$PREFIX/$sp/numpy/_core/include/numpy/ndarrayobject.h" ] || { echo "numpy's headers are not staged"; return 1; }
  # The extension suffix of the target's Python (".cpython-314.so"), from
  # the sysconfig data the python3 component stages: asking the build
  # machine's interpreter (what OpenCV does) would give Linux's.
  suffix=$("$hostpy" -c 'import sys, importlib.util as u
s = u.spec_from_file_location("d", sys.argv[1]); m = u.module_from_spec(s); s.loader.exec_module(m)
print(m.build_time_vars["EXT_SUFFIX"])' "$STAGE$PREFIX/lib/python$QNX_PYV/_sysconfigdata__qnx_.py") || return 1
  [ -n "$suffix" ] || return 1
  local py=(
    -DBUILD_opencv_python3=ON -DBUILD_opencv_python_bindings_generator=ON
    # OpenCV's detection stays off (see ports/opencv): it would find the
    # build machine's Python and numpy. Everything it would have found is
    # named here instead.
    -DOPENCV_PYTHON_SKIP_DETECTION=ON
    # runs the bindings generator (gen2.py) on the build machine; the two
    # versions also turn on the typing stubs (cv2.typing)
    -DPYTHON_DEFAULT_EXECUTABLE="$hostpy" -DPYTHON_DEFAULT_VERSION="$QNX_PYV"
    -DPYTHON3_EXECUTABLE="$hostpy" -DPYTHON3_VERSION_STRING="$QNX_PYV"
    -DPYTHON3_VERSION_MAJOR="${QNX_PYV%%.*}" -DPYTHON3_VERSION_MINOR="${QNX_PYV##*.}"
    -DPYTHON3_INCLUDE_PATH="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPYTHON3_NUMPY_INCLUDE_DIRS="$STAGE$PREFIX/$sp/numpy/_core/include"
    -DPYTHON3_CVPY_SUFFIX="$suffix"
    # linked against libpython, as the other extension modules here are
    -DOPENCV_FORCE_PYTHON_LIBS=ON -DPYTHON3_LIBRARIES="$STAGE$PREFIX/lib/libpython$QNX_PYV.so"
    # relative to the prefix: cv2/ with its loader, cv2/python-3.14/cv2*.so
    -DPYTHON3_PACKAGES_PATH="$sp" -DOPENCV_PYTHON3_INSTALL_PATH="$sp" )
  # The same command qnxbuild runs for a CMake component, with the opencv
  # component's arguments first: a later -D wins.
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
    "${ocv[@]:1}" "${py[@]}"
}
do_build() { cmake --build "$B" -j"$(nproc)" --target opencv_python3; }
# Only the "python" component: the libraries, headers and CMake files of
# this build are the opencv component's files.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" --component python
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/cv2/python-$QNX_PYV"/cv2*.so >/dev/null
}
