VERSION=1.32.0; GIT=https://github.com/microsoft/onnxruntime.git; REF=v1.32.0
DEPS="protobuf"
BUILDSYS=custom
# ORT's CMake lives in cmake/, not the repo root, and it runs protoc during the
# build to generate the ONNX schema sources -- so a host protoc is required.
# ORT 1.32.0 pins protobuf v33.6 (cmake/deps.txt) and generates its ONNX sources
# with it. Handing it the workspace's protoc (29.3) produces gencode the fetched
# 33.6 runtime rejects: "Protobuf C++ gencode is built with an incompatible
# version of Protobuf C++ headers/runtime". So build a *host* protoc at exactly
# the version cmake/deps.txt names; change the two together.
ORT_PROTOBUF_REF=v33.6

# What ORT 1.32.0 needs that 1.20.1 did not:
# - CMake 3.28 or newer (cmake_minimum_required).
# - C++20 (cmake/onnxruntime_language_standard_versions.cmake) and GCC 11.1 or
#   newer; the SDP's GCC 12.2 with libc++ qualifies.
# - Abseil 20250814.0, Eigen 5.0.1, ONNX 1.23.2, protobuf 33.6, flatbuffers
#   23.5.26, re2 2024-07-02: all fetched at configure time from the URLs in
#   cmake/deps.txt, checked against the SHA1 there, and patched by ORT itself
#   (cmake/patches/, needs the host's patch(1)). None of them is taken from
#   staging -- see FETCHCONTENT_TRY_FIND_PACKAGE_MODE below.
# No longer done here, because the fetched versions do not need it:
# - a pre-patched Abseil checkout: MaskedPointer has its default constructor
#   upstream as of 20250814.0;
# - a pre-fetched Eigen: ORT no longer looks for an installed Eigen (the
#   onnxruntime_USE_PREINSTALLED_EIGEN / eigen_SOURCE_PATH switches are dead in
#   1.32.0), it always fetches the commit it pins and applies two patches to
#   it, one of them a correctness fix for SSE2 int64 comparisons.

do_configure() {
  local PBSRC="$SRC_DIR/protobuf-host-$ORT_PROTOBUF_REF"
  local PBB="$BUILD_DIR/host/protobuf-$ORT_PROTOBUF_REF"
  [ -d "$PBSRC" ] || git clone -q --depth 1 -b "$ORT_PROTOBUF_REF" \
      https://github.com/protocolbuffers/protobuf.git "$PBSRC"
  local PBROOT="$PBSRC"; [ -f "$PBSRC/CMakeLists.txt" ] || PBROOT="$PBSRC/cmake"
  if [ ! -e "$PBB/protoc" ]; then
    # protobuf_FORCE_FETCH_DEPENDENCIES: protobuf 22 and later need Abseil. The
    # host protoc gets the Abseil release protobuf itself names
    # (cmake/dependencies.cmake), fetched into its own build directory, rather
    # than whatever Abseil the build machine happens to have installed.
    ( unset CC CXX
      cmake -S "$PBROOT" -B "$PBB" -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_BUILD_SHARED_LIBS=OFF \
        -Dprotobuf_WITH_ZLIB=OFF -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 )
    cmake --build "$PBB" -j"$(nproc)" --target protoc
  fi

  local HOST_PROTOC
  HOST_PROTOC=$(find "$PBB" -maxdepth 1 \( -type f -o -type l \) -name "protoc*" -perm -u+x 2>/dev/null | head -1)
  [ -x "$HOST_PROTOC" ] || { echo "host protoc $ORT_PROTOBUF_REF build failed"; return 1; }
  echo "using host protoc: $HOST_PROTOC ($("$HOST_PROTOC" --version 2>&1))"
  # -std=gnu++20: ORT sets CMAKE_CXX_STANDARD to 20 for its targets and for the
  # dependencies it fetches. The flag is repeated here because CMake's compile
  # probes do not get the target's standard, and libc++ needs one named.
  # --compile-no-warning-as-error: ORT marks its targets COMPILE_WARNING_AS_ERROR.
  # Its warning set is kept clean for GCC with libstdc++ and for clang with
  # libc++; q++ is GCC 12 with libc++, and GCC then reports, as errors, code
  # of the compiler's and the C++ library's own headers that it inlined:
  # '__Y' is used uninitialized (_mm256_undefined_pd, avxintrin.h),
  # array-bounds / stringop-overflow in std::string (__string/
  # constexpr_c_functions.h), alloc-size-larger-than in <new>, and
  # maybe-uninitialized in Abseil's SwissTable (ORT demotes that one itself,
  # but only when CMake reports the compiler as "GNU"; q++ is "QCC").
  # The warnings stay in the build log.
  # onnxruntime_ENABLE_CPUINFO=OFF: ORT marks cpuinfo supported for any aarch64
  # or x86_64 target without checking the OS, but pytorch_cpuinfo has no QNX
  # backend -- it builds with CPUINFO_SUPPORTED_PLATFORM=0, i.e. an empty
  # library, and the link fails on cpuinfo_initialize / cpuinfo_get_cores_count.
  # Turning it off puts ORT on its hardware_concurrency()/sysconf fallback.
  cmake -S "$S/cmake" -B "$B" -G Ninja --compile-no-warning-as-error \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -Donnxruntime_BUILD_SHARED_LIB=ON \
    -Donnxruntime_BUILD_UNIT_TESTS=OFF \
    -Donnxruntime_BUILD_BENCHMARKS=OFF \
    -Donnxruntime_ENABLE_PYTHON=OFF \
    -DPYTHON_EXECUTABLE="$WS/hosttools/bin/python3" -DPython_EXECUTABLE="$WS/hosttools/bin/python3" -DPython3_EXECUTABLE="$WS/hosttools/bin/python3" \
    -Donnxruntime_USE_FULL_PROTOBUF=ON \
    -DONNX_CUSTOM_PROTOC_EXECUTABLE="$HOST_PROTOC" \
    -DProtobuf_PROTOC_EXECUTABLE="$HOST_PROTOC" \
    -Donnxruntime_DISABLE_ABSEIL=OFF \
    -Donnxruntime_USE_NNAPI_BUILTIN=OFF -Donnxruntime_USE_CUDA=OFF \
    -Donnxruntime_USE_OPENVINO=OFF -Donnxruntime_USE_DNNL=OFF \
    -Donnxruntime_USE_XNNPACK=OFF \
    -Donnxruntime_ENABLE_CPUINFO=OFF \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DCMAKE_C_FLAGS="$QNX_PREFIX_MAP_FLAGS" \
    -DCMAKE_CXX_FLAGS="-std=gnu++20 $QNX_PREFIX_MAP_FLAGS" \
    -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=NEVER
    # ^ FETCHCONTENT_TRY_FIND_PACKAGE_MODE=NEVER: FetchContent otherwise
    # satisfies a dependency via find_package when it can, which hits staging:
    # protobuf 29.3, abseil 20260817.0, flatbuffers 24.3.25, re2 2025-11-05,
    # onnx 1.23.2 (built against protobuf 29.3). ORT still generates its ONNX
    # sources with the protoc it pins at 33.6, and its Abseil link list is
    # written for 20250814.0. NEVER forces ORT to vendor every dependency at
    # the versions in cmake/deps.txt, the combination upstream actually tests;
    # they are linked statically into libonnxruntime.so, whose version script
    # exports only the ORT API.
    # ^ CMAKE_C_FLAGS / CMAKE_CXX_FLAGS deliberately replace the toolchain's
    # defaults, which put <stage>/include on every compile line. Those flags
    # come ahead of the include directories CMake adds for system-style
    # dependencies, so the staged protobuf 29.3 and abseil 20260817.0 headers
    # can shadow the ones ORT fetched, leaving its 33.6 gencode compiling
    # against the wrong runtime (incomplete onnx::TensorProto and friends).
    # QNX_PREFIX_MAP_FLAGS is the part of the defaults that is kept: build
    # paths mapped to neutral names in what the compiler records.
}
do_build()   { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
