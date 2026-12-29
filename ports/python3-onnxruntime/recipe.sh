# onnxruntime (Python): the Python API of ONNX Runtime -- InferenceSession
# (load an ONNX model, run it on numpy arrays), SessionOptions, the graph
# optimization and quantization tools of the onnxruntime package.
# The version of ports/onnxruntime, as a component of its own: upstream's
# Python module (onnxruntime_pybind11_state) is not a wrapper of
# libonnxruntime.so, it links ONNX Runtime's static libraries itself, so the
# sources are compiled once more here with onnxruntime_ENABLE_PYTHON=ON and
# the C/C++ component keeps having no Python dependency. The two are updated
# together (same sources, same QNX patches, same pinned dependencies).
VERSION=1.32.0; GIT=https://github.com/microsoft/onnxruntime.git; REF=v1.32.0
# numpy: the module is compiled against numpy's C API headers and imports
# numpy. zlib, libiconv: linked by the module. python3-packaging,
# python3-protobuf: named by the wheel's requirements (the model tools).
DEPS="python3 numpy zlib libiconv python3-packaging python3-protobuf"
RUNTIME_DEPS="python3 numpy python3-packaging python3-protobuf python3-flatbuffers"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The protoc of the build machine, in the version ONNX Runtime pins
# (cmake/deps.txt) -- see ports/onnxruntime/recipe.sh, which builds the same
# one in the same place.
ORT_PROTOBUF_REF=v33.6
# The source tree is this component's own (the build writes the Python
# package next to it), with the QNX patches of ports/onnxruntime.
do_fetch() {
  local p o
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT"
  # The upstream repository has been unreachable at times: the original
  # source kept for ports/onnxruntime is the same tree (scripts/qnxbuild
  # falls back to it in the same way).
  if [ -z "$(ls -A "$SRCROOT" 2>/dev/null)" ]; then
    for o in "$WS/dist/onnxruntime-$VERSION-orig.tar.gz" "$WS/ported/onnxruntime/$VERSION/onnxruntime-$VERSION-orig.tar.gz"; do
      [ -f "$o" ] || continue
      echo "-- $GIT unavailable: the kept original source $(basename "$o")"
      rm -rf "$SRCROOT"; mkdir -p "$SRCROOT"
      tar xf "$o" -C "$SRCROOT" --strip-components=1 || rm -rf "$SRCROOT"
      break
    done
  fi
  [ -n "$(ls -A "$SRCROOT" 2>/dev/null)" ] || { rm -rf "$SRCROOT"; return 1; }
  for p in "$RECIPE_DIR"/onnxruntime/patches/*.patch; do
    echo "-- patch (onnxruntime) $(basename "$p")"
    patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
_ort_host_protoc() {
  local PBSRC="$SRC_DIR/protobuf-host-$ORT_PROTOBUF_REF" PBB="$BUILD_DIR/host/protobuf-$ORT_PROTOBUF_REF"
  if [ ! -e "$PBB/protoc" ]; then
    [ -d "$PBSRC" ] || git clone -q --depth 1 -b "$ORT_PROTOBUF_REF" https://github.com/protocolbuffers/protobuf.git "$PBSRC" >&2 || return 1
    ( unset CC CXX
      cmake -S "$PBSRC" -B "$PBB" -G Ninja -DCMAKE_BUILD_TYPE=Release -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_BUILD_SHARED_LIBS=OFF \
        -Dprotobuf_WITH_ZLIB=OFF -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON -DCMAKE_POLICY_VERSION_MINIMUM=3.5 >&2 &&
      cmake --build "$PBB" -j"$(nproc)" --target protoc >&2 ) || return 1
  fi
  find "$PBB" -maxdepth 1 \( -type f -o -type l \) -name "protoc*" -perm -u+x | head -1
}
do_configure() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" npv protoc
  npv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$RECIPE_DIR/numpy/recipe.sh")
  [ -f "$sp/numpy/_core/include/numpy/arrayobject.h" ] || { echo "staged numpy headers missing: build ports/numpy first"; return 1; }
  protoc=$(_ort_host_protoc) && [ -x "$protoc" ] || { echo "host protoc $ORT_PROTOBUF_REF build failed"; return 1; }
  # The build venv runs ONNX Runtime's code generators and setup.py: numpy is
  # the build machine's, of the target's version (CMake asks the interpreter
  # for its version); the headers the module is compiled against are the
  # staged ones (Python_NumPy_INCLUDE_DIR).
  qnx_py_venv "setuptools>=61" packaging "numpy==$npv" || return 1
  # The options of ports/onnxruntime/recipe.sh (each explained there), with
  # the Python module instead of the shared library.
  cmake -S "$S/cmake" -B "$B/build" -G Ninja --compile-no-warning-as-error \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -Donnxruntime_BUILD_SHARED_LIB=OFF -Donnxruntime_BUILD_UNIT_TESTS=OFF -Donnxruntime_BUILD_BENCHMARKS=OFF \
    -Donnxruntime_ENABLE_PYTHON=ON \
    -DPython_EXECUTABLE="$B/venv/bin/python" \
    -DPython_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -DPython_NumPy_INCLUDE_DIR="$sp/numpy/_core/include" \
    -Donnxruntime_USE_FULL_PROTOBUF=ON -DONNX_CUSTOM_PROTOC_EXECUTABLE="$protoc" -DProtobuf_PROTOC_EXECUTABLE="$protoc" \
    -Donnxruntime_DISABLE_ABSEIL=OFF -Donnxruntime_USE_NNAPI_BUILTIN=OFF -Donnxruntime_USE_CUDA=OFF \
    -Donnxruntime_USE_OPENVINO=OFF -Donnxruntime_USE_DNNL=OFF -Donnxruntime_USE_XNNPACK=OFF \
    -Donnxruntime_ENABLE_CPUINFO=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DCMAKE_C_FLAGS="$QNX_PREFIX_MAP_FLAGS" -DCMAKE_CXX_FLAGS="-std=gnu++20 $QNX_PREFIX_MAP_FLAGS" \
    -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=NEVER
}
# The module target also assembles the Python package (onnxruntime/ with
# capi/onnxruntime_pybind11_state.so) in the build directory;
# the wheel is made there (upstream runs setup.py from that directory too) with the target's sysconfig
# data, as qnx_py_wheel does for the other extension modules.
do_build() {
  cmake --build "$B/build" -j"$(nproc)" --target onnxruntime_pybind11_state || return 1
  [ -f "$B/build/onnxruntime/capi/onnxruntime_pybind11_state.so" ] || { echo "the Python package was not assembled in $B/build"; return 1; }
  # libonnxruntime_providers_shared.so (the bridge to execution providers
  # built as separate libraries; none is built here) is installed by the
  # onnxruntime component under the same soname: a second copy must not be
  # shipped, so it is left out of the wheel.
  rm -f "$B/build/onnxruntime/capi/libonnxruntime_providers_shared.so"
  rm -rf "$B/wheel" && mkdir -p "$B/wheel" && cd "$B/build" && \
  PATH="$B/venv/bin:$PATH" _PYTHON_SYSCONFIGDATA_NAME=_sysconfigdata__qnx_ _PYTHON_HOST_PLATFORM="qnx_8_0_0_$QNX_CPU" \
    "$B/venv/bin/python" "$S/setup.py" bdist_wheel --dist-dir "$B/wheel"
}
do_install() { qnx_py_install; }
