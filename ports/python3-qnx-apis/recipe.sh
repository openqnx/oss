VERSION=0.0.1; GIT=https://github.com/qnx/python3-qnx-apis.git; COMMIT=dfc95c4e5d6ec1e6e2ff8c168a3b0906778b7b79
# qnx_apis: QNX's own replacements for the parts of cv2 that OpenCV has no
# QNX backend for -- VideoCapture on the Sensor Framework's camera API
# (libcamapi) and namedWindow/imshow/waitKey on Screen with EGL/GLES 3 --
# with the signatures of the cv2 functions, so that a script written for
# cv2.VideoCapture and cv2.imshow runs after "import qnx_apis" in their
# place. A pybind11 extension (_qnx_apis_impl) and a small Python package.
#
# Upstream has no release and no tag: the version is pyproject.toml's, the
# source is pinned to a commit.
#
# libcamapi, libscreen, libEGL and libGLESv2 are QNX's (the SDP's) libraries,
# linked from the SDP and not packaged; the target needs them, and a running
# Screen and sensor service to show or capture anything. Without a camera
# VideoCapture.isOpened() is False.
#
# The extension compiles two files of OpenCV's own Python bindings
# (cv2_convert.cpp, cv2_numpy.cpp: numpy array <-> cv::Mat). Upstream takes
# them from a git submodule, qnx-ports' OpenCV fork at 4.12.0 -- a full
# OpenCV checkout for two files. They are taken from the source tree the
# opencv and python3-opencv components are built from instead (the same
# version, and the cv::Mat they convert is that build's), so the submodule
# is not fetched.
do_fetch() {
  git init -q "$SRCROOT" && git -C "$SRCROOT" remote add origin "$GIT" \
    && git -C "$SRCROOT" fetch -q --depth 1 origin "$COMMIT" \
    && git -C "$SRCROOT" -c advice.detachedHead=false checkout -q FETCH_HEAD
}
DEPS="python3 numpy opencv python3-opencv"
# qnx_apis imports cv2 and numpy; libopencv_core/imgproc are found from the
# extension's DT_NEEDED.
RUNTIME_DEPS="python3 numpy python3-opencv"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_configure() {
  local src2="$SRC_DIR/opencv/modules/python/src2"
  [ -f "$src2/cv2_convert.cpp" ] || { echo "the opencv source tree is not there ($src2): scripts/qnxbuild -a $QNX_ARCH -f python3-opencv"; return 1; }
  rm -rf "$S/third_party/opencv/modules/python/src2" && mkdir -p "$S/third_party/opencv/modules/python" \
    && cp -R "$src2" "$S/third_party/opencv/modules/python/" || return 1
  # pybind11's setup helpers (Pybind11Extension) and headers, in the version
  # of the pybind11 component.
  qnx_py_venv "setuptools>=77" "pybind11==3.1.0"
}
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  local py="$STAGE$PREFIX/include/python$QNX_PYV"
  # patches/0001: OpenCV's and numpy's headers of the staging tree
  QNX_APIS_INCLUDE_DIRS="$STAGE$PREFIX/include/opencv4:$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" \
  CFLAGS="-O2 -D_QNX_SOURCE -I$py" CXXFLAGS="-O2 -D_QNX_SOURCE -I$py" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
do_install() { qnx_py_install; }
