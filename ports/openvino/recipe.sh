# OpenVINO: Intel's toolkit for running neural networks -- the runtime
# (libopenvino), the CPU plugin, the model readers (IR, ONNX, TensorFlow,
# TensorFlow Lite, PaddlePaddle, PyTorch and GGUF front ends; the PyTorch one
# takes models traced in Python, the GGUF one -- llama.cpp's files, built since
# 2026.5 -- is loaded by name only), the C API and benchmark_app. The JAX reader is
# for Python only (OpenVINO installs it only with the Python package):
# python3-openvino has it.
# QNX's port is github.com/qnx-ports/openvino (branch qnx-2026.1.2) with its
# forks of the CPU plugin's oneDNN and MLAS; what was taken from it and what
# was changed is in the patches (0001, 0004, 0005: QNX's; the rest ours) and
# in the port notes.
VERSION=2026.5.1; GIT=https://github.com/openvinotoolkit/openvino.git; REF=2026.5.1
# onetbb: the threading runtime (THREADING=TBB). protobuf + onnx: the ONNX,
# TensorFlow and PaddlePaddle readers (ONNX's own library, not the bundled
# copy). pugixml: the IR reader. snappy: compressed TensorFlow checkpoints.
# flatbuffers: the TensorFlow Lite reader (headers only).
# nlohmann_json, gflags, zlib: the runtime's JSON and the samples.
# computelibrary (aarch64 only; nothing to do on x86_64): the CPU plugin's
# Arm kernels, which it cannot do without on aarch64.
DEPS="onetbb protobuf onnx flatbuffers pugixml snappy nlohmann_json gflags zlib computelibrary"
BUILDSYS=custom

# What stays bundled (the git submodules of the tag), and why:
# - the CPU plugin's oneDNN is OpenVINO's fork (openvinotoolkit/oneDNN), with
#   API the plugin needs that the oneDNN component does not have; it is
#   linked statically into libopenvino_intel_cpu_plugin.so under its own
#   library name and with hidden symbols.
# - MLAS (openvinotoolkit/mlas), KleidiAI (aarch64) and Xbyak (x86-64,
#   header-only): the plugin's kernels, not separate components here.
# Not built: the GPU and NPU plugins (Intel graphics and NPUs, OpenCL and
# Level Zero; none on QNX), Python and JavaScript bindings (Python: the
# python3-openvino component), tests, ITT tracing (Intel VTune).

# ONNX, TensorFlow and PaddlePaddle readers compile their .proto files during
# the build with protoc, which must run on the build machine and be exactly
# the staged protobuf's version (29.6): protobuf's generated code compiles
# only against the same runtime. Built like the onnx component's, in the same
# place, so the two share it.
_host_protoc() {
  local HB="$BUILD_DIR/host/protobuf" p
  p=$(find "$HB" -maxdepth 1 -name 'protoc*' -type f -perm -u+x 2>/dev/null | head -1)
  if [ -z "$p" ]; then
    local PS="$SRC_DIR/protobuf"
    [ -d "$PS" ] || git clone -q --depth 1 -b v29.6 --recurse-submodules https://github.com/protocolbuffers/protobuf.git "$PS"
    cmake -S "$PS" -B "$HB" -G Ninja -DCMAKE_BUILD_TYPE=Release -Dprotobuf_BUILD_TESTS=OFF \
      -Dprotobuf_ABSL_PROVIDER=module -DBUILD_SHARED_LIBS=OFF >&2 && cmake --build "$HB" --target protoc >&2
    p=$(find "$HB" -maxdepth 1 -name 'protoc*' -type f -perm -u+x | head -1)
  fi
  echo "$p"
}

# The TensorFlow Lite reader compiles its schema with flatc, which must run
# on the build machine and be the version of the flatbuffers headers it is
# compiled against: the flatbuffers component's (the toolchain puts the
# staged headers first, so OpenVINO's bundled 24.3.25 cannot be used: its
# generated code stops on "Non-compatible flatbuffers version included").
# So flatc and the CMake package of that same version are built for the
# build machine, in the build directory, and OpenVINO is pointed at them
# (ENABLE_SYSTEM_FLATBUFFERS; it takes the include directory and flatc from
# them, no library). Nothing of it is installed.
_host_flatc() {
  local ref; ref=$(sed -n 's/.*REF=\(v[0-9.]*\).*/\1/p' "$WS/ports/flatbuffers/recipe.sh" | head -1)
  [ -n "$ref" ] || return 1
  local HS="$BUILD_DIR/host/flatbuffers-$ref" HI="$BUILD_DIR/host/flatbuffers-$ref-install"
  if [ ! -x "$HI/bin/flatc" ]; then
    rm -rf "$HS" "$HI"
    git clone -q --depth 1 -b "$ref" https://github.com/google/flatbuffers.git "$HS/src" >&2 || return 1
    cmake -S "$HS/src" -B "$HS/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HI" \
      -DFLATBUFFERS_BUILD_TESTS=OFF -DFLATBUFFERS_BUILD_FLATHASH=OFF -DFLATBUFFERS_BUILD_FLATC=ON \
      -DFLATBUFFERS_BUILD_FLATLIB=ON -DFLATBUFFERS_BUILD_SHAREDLIB=OFF >&2 \
      && cmake --build "$HS/build" >&2 && cmake --install "$HS/build" >&2 || return 1
  fi
  echo "$HI/lib/cmake/flatbuffers"
}

# The CMake arguments, as a function that fills OV_ARGS: python3-openvino
# configures this same tree with them (plus its Python options).
_ov_args() {
  local protoc; protoc=$(_host_protoc); [ -x "$protoc" ] || { echo "no host protoc" >&2; return 1; }
  local fbdir; fbdir=$(_host_flatc); [ -f "$fbdir/flatbuffers-config.cmake" ] || { echo "no host flatc" >&2; return 1; }
  # --compile-no-warning-as-error: OpenVINO's CI turns warnings into errors;
  # GCC 12 with libc++ warns in places its CI compilers do not.
  # CPACK_GENERATOR=CONDA-FORGE: OpenVINO's install layout for distributions
  # that package it (lib/, include/, lib/openvino-<ver>/ for the plugins,
  # lib/cmake/openvino<ver>/, no RPATH, no bundled TBB); the default layout is
  # Intel's archive one (runtime/lib/intel64/...).
  # ENABLE_SYSTEM_*: the workspace's TBB, pugixml, protobuf, snappy, gflags and
  # zlib (gflags/zlib: patch 0001); without SYSTEM_TBB OpenVINO downloads a
  # prebuilt Linux TBB. TBBBind (NUMA/hybrid pinning) is also a prebuilt
  # Linux download (with hwloc): off.
  # ENABLE_TEMPLATE: the template plugin is a sample for plugin writers.
  # CMAKE_DISABLE_FIND_PACKAGE_OpenCV: the samples (benchmark_app too) use
  # OpenCV, when they find it, only to read pictures as input; without it
  # they take random or binary input. Not looked for, so that what openvino
  # depends on does not change with what happens to be staged.
  # ENABLE_NCC_STYLE / CLANG_FORMAT: source style checks, which need
  # libclang and do not change the build.
  OV_ARGS=( --compile-no-warning-as-error
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake"
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    -DCPACK_GENERATOR=CONDA-FORGE
    -DENABLE_INTEL_CPU=ON -DENABLE_INTEL_GPU=OFF -DENABLE_INTEL_NPU=OFF -DENABLE_ONEDNN_FOR_GPU=OFF
    -DENABLE_PYTHON=OFF -DENABLE_WHEEL=OFF -DENABLE_JS=OFF
    -DENABLE_TESTS=OFF -DENABLE_FUNCTIONAL_TESTS=OFF -DENABLE_SAMPLES=ON -DENABLE_TEMPLATE=OFF
    -DTHREADING=TBB -DENABLE_SYSTEM_TBB=ON -DENABLE_TBBBIND_2_5=OFF
    -DENABLE_SYSTEM_PUGIXML=ON -DENABLE_SYSTEM_SNAPPY=ON -DENABLE_SYSTEM_GFLAGS=ON -DENABLE_SYSTEM_ZLIB=ON
    -DENABLE_SYSTEM_PROTOBUF=ON -DProtobuf_PROTOC_EXECUTABLE="$protoc"
    -DENABLE_SYSTEM_FLATBUFFERS=ON -DFlatbuffers_DIR="$fbdir"
    -DENABLE_OV_ONNX_FRONTEND=ON -DENABLE_OV_IR_FRONTEND=ON -DENABLE_OV_TF_FRONTEND=ON
    -DENABLE_OV_TF_LITE_FRONTEND=ON -DENABLE_OV_PADDLE_FRONTEND=ON
    -DENABLE_OV_PYTORCH_FRONTEND=ON -DENABLE_OV_JAX_FRONTEND=ON -DENABLE_OV_GGUF_FRONTEND=ON
    -DENABLE_PROFILING_ITT=OFF -DENABLE_PROFILING_FIRST_INFERENCE=OFF
    -DENABLE_NCC_STYLE=OFF -DENABLE_CLANG_FORMAT=OFF -DCMAKE_DISABLE_FIND_PACKAGE_OpenCV=ON )
  # aarch64: the CPU plugin links the ComputeLibrary component's shared
  # libarm_compute.so (patch 0004) instead of building its own copy with SCons.
  # Its headers come from the staging tree's include directory, which the
  # toolchain file puts on every compile (ARM_COMPUTE_INCLUDE_DIR would add it
  # once more, as -I, in front of OpenVINO's own oneDNN: see patch 0011).
  [ "$QNX_ARCH" = aarch64le ] && OV_ARGS+=( -DARM_COMPUTE_LIB_DIR="$STAGE_SYSROOT$PREFIX/lib" )
  return 0
}
do_configure() { _ov_args || return 1; cmake -S "$S" -B "$B" -G Ninja "${OV_ARGS[@]}"; }
# -k 0: one pass shows every file that fails to compile (the build still fails).
do_build() { cmake --build "$B" -j"$(nproc)" -- -k 0; }
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # The samples are an install component of their own (samples_bin, not
  # installed by default). benchmark_app (throughput/latency of any model on
  # any device) and hello_query_device (lists the devices and their
  # properties) are tools: bin/. The other samples keep their generic names
  # (hello_classification, sync_benchmark, ...) out of bin/.
  local sb="$B/samples-install"
  rm -rf "$sb"; cmake --install "$B" --component samples_bin --prefix "$sb" || return 1
  mkdir -p "$STAGE$PREFIX/bin" "$STAGE$PREFIX/libexec/openvino"
  local f
  for f in "$sb"/samples_bin/*; do
    case $(basename "$f") in
      benchmark_app|hello_query_device) install -m 755 "$f" "$STAGE$PREFIX/bin/" ;;
      *) install -m 755 "$f" "$STAGE$PREFIX/libexec/openvino/" ;;
    esac
  done
  rm -rf "$sb"
  # Never ship a copy of another component's library (one soname, one
  # package): OpenVINO can install TBB and pugixml next to itself. ($STAGE is
  # this component's own install root here.)
  if find "$STAGE" \( -path '*/runtime/3rdparty*' -o -name 'libtbb*' -o -name 'libpugixml*' \) | grep -q .; then
    echo "OpenVINO installed third-party libraries of its own"; return 1
  fi
}
