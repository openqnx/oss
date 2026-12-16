# pyzmq (module zmq): the Python binding of ZeroMQ -- contexts, every socket
# type, polling, multipart messages, CURVE security, the asyncio and Tornado
# integrations, devices and the authenticator. Jupyter's kernels and
# clients talk over it.
# Its Cython backend (zmq/backend/cython/_zmq) is compiled for the QNX
# target by scikit-build-core, as ml_dtypes is (scripts/lib/pywheel.sh);
# Cython runs on the build machine, in the build venv.
# It links the ported libzmq (ports/libzmq: CURVE through libsodium) and
# never builds the copy of libzmq and libsodium pyzmq can bundle.
VERSION=27.3.0
TARBALL=https://files.pythonhosted.org/packages/e2/e1/ea46ab0d707219c098065a37d2add5b53d3b124241aa19429bcd0863e5b4/pyzmq-27.3.0.tar.gz
SHA256=bbedb3d1d99babc625f1dd9d7438acefd442b36b75073fd6bc1ef7c0a4b96d56
DEPS="python3 libzmq"
RUNTIME_DEPS="python3 libzmq"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "scikit-build-core>=0.10" "cython>=3.0.0" packaging; }
# CMake is pointed at the QNX toolchain and the target's Python headers
# (FindPython would otherwise take the build machine's, and name the module
# with its SOABI). libzmq is found through its CMake package in the staging
# tree (ZMQ_PREFIX=auto, re-rooted by the toolchain file); PYZMQ_NO_BUNDLE
# makes a missing libzmq an error instead of a download. No RPATH: pyzmq
# would otherwise record the staging tree's lib directory in the module,
# and the target finds libzmq in its own library path.
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release \
    -Ccmake.define.ZMQ_PREFIX=auto \
    -Ccmake.define.PYZMQ_NO_BUNDLE=ON \
    -Ccmake.define.PYZMQ_LIBZMQ_RPATH=OFF
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/zmq/backend/cython/"_zmq*.so >/dev/null
}
