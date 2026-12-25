VERSION=2.16.1; GIT=https://github.com/tensorflow/tensorflow.git; REF=v2.16.1
# tflite_runtime: the Python package of TensorFlow Lite (tflite_runtime.
# interpreter.Interpreter, the pybind11 module _pywrap_tensorflow_interpreter_
# wrapper), built as upstream's tensorflow/lite/tools/pip_package/
# build_pip_package_with_cmake.sh does, in the form QNX's patch to that script
# gives it (TENSORFLOW_TARGET=nto: CMake is run before the script, which then
# only assembles the package from CMAKE_BUILD_DIR).
# The same TensorFlow release as the tensorflow-lite component (2.16.1, whose
# QNX patches exist); QNX's package list names 2.21.0, for which there are no
# QNX patches yet.
# The source, its QNX patches and the pinned dependencies (abseil, cpuinfo,
# ruy, farmhash, Eigen, ml_dtypes, with their QNX patches) are the
# tensorflow-lite recipe's: ports/tensorflow-lite is read for them, nothing is
# copied. Unlike the tensorflow-lite component, TFLite is linked statically
# into the module (BUILD_SHARED_LIBS=OFF, position independent), as upstream's
# wheel is: the module needs no libtensorflow-lite.so at run time, and so has
# no second copy of TFLite's XNNPACK, pthreadpool or farmhash libraries next
# to the components of those names. XNNPACK is on, as in the tensorflow-lite
# component (its assembly kernels off, as there).
# Headers come from the staging tree: Python's, pybind11's (the pybind11
# component) and numpy's C API (numpy/_core/include); the module is linked
# with libpython like the other extension modules here. LIBRT=OFF: abseil
# links -lrt when find_library finds one; QNX has those functions in libc.
# The wheel is made by the patched script with the build machine's Python of
# the target's version (scripts/lib/pywheel.sh) and unpacked into
# site-packages.
DEPS="python3 numpy pybind11"
RUNTIME_DEPS="python3 numpy"
source "$RECIPE_DIR/tensorflow-lite/recipe.sh"
VERSION=2.16.1; GIT=https://github.com/tensorflow/tensorflow.git; REF=v2.16.1
BUILDSYS=custom
SUBDIR=tensorflow/lite
source "$WS/scripts/lib/pywheel.sh"
# tensorflow-lite's QNX patches go on the TensorFlow tree first (qnxbuild only
# applies this port's own patches/), then its do_patch fetches and patches the
# pinned dependencies.
eval "$(declare -f do_patch | sed '1s/^do_patch/_tfl_do_patch/')"
do_patch() {
  local p
  for p in "$RECIPE_DIR/tensorflow-lite/patches"/*.patch; do
    echo "-- patch (tensorflow-lite) $(basename "$p")"
    patch -p1 -d "$SRCROOT" < "$p" || return 1
  done
  _tfl_do_patch
}
do_configure() {
  local d="$SRCROOT/_qnx_deps" py="$STAGE$PREFIX/include/python$QNX_PYV"
  local np="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include"
  local inc="-I$py -I$STAGE$PREFIX/include -I$np"
  qnx_py_venv setuptools wheel || return 1
  # FARMHASH_LITTLE_ENDIAN / __LITTLE_ENDIAN__: as in tensorflow-lite (farmhash
  # otherwise looks for <endian.h>).
  CFLAGS="-DFARMHASH_LITTLE_ENDIAN -D__LITTLE_ENDIAN__ $QNX_PREFIX_MAP_FLAGS $inc" \
  CXXFLAGS="-DFARMHASH_LITTLE_ENDIAN -D__LITTLE_ENDIAN__ $QNX_PREFIX_MAP_FLAGS $inc" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  cmake -S "$S" -B "$B/cmake_build" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DTFLITE_ENABLE_INSTALL=OFF \
    -DTFLITE_ENABLE_XNNPACK=ON -DXNNPACK_ENABLE_ASSEMBLY=OFF -DTFLITE_KERNEL_TEST=OFF \
    -DTFLITE_ENABLE_GPU=OFF -DTFLITE_ENABLE_NNAPI=OFF \
    -DQNX_PATCH_DIR="$RECIPE_DIR/tensorflow-lite/deps/fetchcontent" \
    -DXNNPACK_PATCH_CMD="patch;-p1;-i;$RECIPE_DIR/tensorflow-lite/deps/fetchcontent/XNNPACK.patch" \
    -DPTHREADPOOL_PATCH_CMD="patch;-p1;-i;$RECIPE_DIR/tensorflow-lite/deps/fetchcontent/pthreadpool.patch" \
    -DFETCHCONTENT_SOURCE_DIR_ABSEIL-CPP="$d/abseil-cpp" \
    -DFETCHCONTENT_SOURCE_DIR_CPUINFO="$d/cpuinfo" \
    -DFETCHCONTENT_SOURCE_DIR_RUY="$d/ruy" \
    -DFETCHCONTENT_SOURCE_DIR_FARMHASH="$d/farmhash" \
    -DFETCHCONTENT_SOURCE_DIR_EIGEN="$d/eigen" \
    -DFETCHCONTENT_SOURCE_DIR_ML_DTYPES="$d/ml_dtypes" \
    -DCMAKE_SHARED_LINKER_FLAGS="-L$STAGE$PREFIX/lib -lpython$QNX_PYV" -DLIBRT=OFF \
    -DPython3_EXECUTABLE=/usr/bin/python3
}
do_build() {
  cmake --build "$B/cmake_build" -j"$(nproc)" -t _pywrap_tensorflow_interpreter_wrapper || return 1
  # The package: upstream's script, as patched by QNX. Its setup.py is run by
  # the build venv; the platform name is the one the other QNX wheels here use.
  rm -rf "$B/pkg" "$B/wheel" && mkdir -p "$B/wheel" && \
  env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS \
    CI_BUILD_PYTHON="$B/venv/bin/python" TENSORFLOW_TARGET=nto BUILD_DIR="$B/pkg" \
    CMAKE_BUILD_DIR="$B/cmake_build" WHEEL_PLATFORM_NAME="qnx_8_0_0_$QNX_CPU" \
    bash "$S/tools/pip_package/build_pip_package_with_cmake.sh" || return 1
  cp "$B"/pkg/dist/*.whl "$B/wheel/"
}
do_install() { qnx_py_install; }
