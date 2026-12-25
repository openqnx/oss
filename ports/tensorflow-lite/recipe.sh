VERSION=2.22.1; GIT=https://github.com/tensorflow/tensorflow.git; REF=v2.22.1
# TensorFlow Lite (the C/C++ inference runtime, tensorflow/lite). patches/
# holds the QNX changes to TensorFlow's own tree (the qnx-ports series, made
# again for 2.22.1).
#
# TFLite's CMake downloads its dependencies at configure time (FetchContent),
# pinned to exact commits. The ones that need a QNX change, or that something
# else here needs first, are fetched by do_patch at the commits TensorFlow
# 2.22.1 pins (tensorflow/lite/tools/cmake/modules, cmake/Download*.cmake),
# patched from deps/<name>/*.patch and handed to CMake as source directories:
#  - cpuinfo: no QNX support upstream (deps/cpuinfo: the QNX layer, and AVX2/
#    FMA3 read from CPUID instead of assumed).
#  - XNNPACK: refuses an unknown system name (deps/XNNPACK).
#  - farmhash: the qnx-ports fork's QNX commits (deps/farmhash).
#  - flatbuffers: also the source of the flatc built for the build machine
#    (see _tfl_host_flatc).
#  - abseil-cpp, ruy, pthreadpool, ml_dtypes: unchanged. abseil 20260526.0
#    builds for QNX as it is (the abseil component does too); the six QNX
#    patches the 2.16.1 port applied to abseil 20230802 are gone. ml_dtypes
#    is fetched without its git submodules: its third_party/eigen is a
#    gitlab.com submodule, and TFLite only uses ml_dtypes' headers, with its
#    own Eigen.
# The rest (gemmlowp, fft2d, NEON_2_SSE, FP16, FXdiv) is downloaded by CMake.
BUILDSYS=custom
SUBDIR=tensorflow/lite
# name|repository|commit
TFL_DEPS="abseil-cpp|https://github.com/abseil/abseil-cpp|5650e9cf76d3be4318d5fa3af38ee483ddfd5e4a
cpuinfo|https://github.com/pytorch/cpuinfo|8ce83db858065145192c97af90cb668ad72a12e9
ruy|https://github.com/google/ruy|3286a34cc8de6149ac6844107dfdffac91531e72
farmhash|https://github.com/google/farmhash|0d859a811870d10f53a594927d0d0b97573ad06d
ml_dtypes|https://github.com/jax-ml/ml_dtypes|00d98cd92ade342fef589c0470379abb27baebe9
XNNPACK|https://github.com/google/XNNPACK|d89ef6669a14db203b3b7935b1b3862cb63fb6df
pthreadpool|https://github.com/google/pthreadpool|15a6644ba1c45f1acc16ac1e883efc3e56c6bed2
flatbuffers|https://github.com/google/flatbuffers|187240970746d00bbd26b0f5873ed54d2477f9f3"

do_patch() {
  local line name url commit dir p
  for line in $TFL_DEPS; do
    IFS='|' read -r name url commit <<<"$line"
    dir="$SRCROOT/_qnx_deps/$name"
    git init -q "$dir" && git -C "$dir" remote add origin "$url" && \
      git -C "$dir" fetch -q --depth 1 origin "$commit" && \
      git -C "$dir" -c advice.detachedHead=false checkout -q FETCH_HEAD || return 1
    for p in "$RECIPE_DIR/tensorflow-lite/deps/$name"/*.patch; do
      [ -e "$p" ] || continue
      echo "-- patch $name: $(basename "$p")"
      patch -p1 -d "$dir" < "$p" || return 1
    done
  done
  # Eigen as the archive of the commit TensorFlow pins (tools/cmake/modules/
  # eigen.cmake): cloning gitlab.com over git kept failing ("GitLab is
  # currently unable to handle this request").
  local t="$WS/dist/eigen-$TFL_EIGEN_COMMIT.tar.gz" e="$SRCROOT/_qnx_deps/eigen"
  [ -f "$t" ] || curl -fsSL -o "$t" "https://gitlab.com/libeigen/eigen/-/archive/$TFL_EIGEN_COMMIT/eigen-$TFL_EIGEN_COMMIT.tar.gz" || return 1
  echo "$TFL_EIGEN_SHA256  $t" | sha256sum -c --status || { echo "checksum mismatch: $t"; rm -f "$t"; return 1; }
  mkdir -p "$e" && tar xzf "$t" -C "$e" --strip-components=1
}
TFL_EIGEN_COMMIT=ea13a98decd497a8c5588fb5de71b57bcf10d864
TFL_EIGEN_SHA256=35c6126e246585d9cf6600b65471582c2701aae64b784a6fd19168a90cfc841e
# abseil 20260526.0 is the tag of that commit; flatbuffers 18724097 is v25.9.23.

# flatc. Since 2.19 the schemas of the XNNPACK delegate's weight cache (and
# others) are compiled during the build, with the flatbuffers TensorFlow pins,
# and a cross build must be given a flatc that runs on the build machine
# (TFLITE_HOST_TOOLS_DIR; configure stops without it). Built here once per
# flatbuffers commit, natively, from the tree do_patch fetched.
_tfl_host_flatc() {
  local H="$BUILD_DIR/host/tensorflow-lite-$VERSION"
  TFL_HOST_TOOLS="$H/flatc"
  [ -x "$H/flatc/bin/flatc" ] && return 0
  rm -rf "$H/flatc" "$H/flatc-build"; mkdir -p "$H"
  env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS cmake -S "$SRCROOT/_qnx_deps/flatbuffers" -B "$H/flatc-build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$H/flatc" \
    -DFLATBUFFERS_BUILD_FLATC=ON -DFLATBUFFERS_INSTALL=ON -DFLATBUFFERS_BUILD_FLATHASH=OFF \
    -DFLATBUFFERS_BUILD_FLATLIB=OFF -DFLATBUFFERS_BUILD_TESTS=OFF \
    && cmake --build "$H/flatc-build" -j"$(nproc)" && cmake --install "$H/flatc-build" || return 1
  [ -x "$H/flatc/bin/flatc" ]
}
# What both builds of TFLite here (this one and python3-tflite-runtime) pass:
# the fetched trees, the host flatc, and XNNPACK's instruction sets.
# XNNPACK decides by compiler id and version which instruction set extensions
# the compiler can build, and knows "GNU" and "Clang"; CMake calls qcc "QCC",
# so none of its limits apply. Given here is what its CMakeLists sets for
# GCC 12, the SDP's compiler: no AVX-VNNI-INT8, AMX, AVX512-FP16 or
# AVX512-BF16 kernels. Arm SME/SME2: GCC 12 cannot build them, and the
# cpuinfo QNX layer reports no SME. KleidiAI (Arm) is downloaded at configure
# time and needs SME as well.
# Eigen's BLAS/LAPACK/demos: this Eigen builds them by default; TFLite uses
# the headers.
# TENSORFLOW_SOURCE_DIR: without it TFLite's CMakeLists clones TensorFlow
# again (at v2.21.0-rc0, a tag left behind upstream) and compiles the parts
# outside tensorflow/lite from that other release.
_tfl_common_args() {
  local d="$SRCROOT/_qnx_deps"
  TFL_ARGS=(
    -DTENSORFLOW_SOURCE_DIR="$SRCROOT"
    -DTFLITE_HOST_TOOLS_DIR="$TFL_HOST_TOOLS"
    -DFETCHCONTENT_SOURCE_DIR_ABSEIL-CPP="$d/abseil-cpp"
    -DFETCHCONTENT_SOURCE_DIR_CPUINFO="$d/cpuinfo"
    -DFETCHCONTENT_SOURCE_DIR_RUY="$d/ruy"
    -DFETCHCONTENT_SOURCE_DIR_FARMHASH="$d/farmhash"
    -DFETCHCONTENT_SOURCE_DIR_EIGEN="$d/eigen"
    -DFETCHCONTENT_SOURCE_DIR_ML_DTYPES="$d/ml_dtypes"
    -DFETCHCONTENT_SOURCE_DIR_XNNPACK="$d/XNNPACK"
    -DFETCHCONTENT_SOURCE_DIR_FLATBUFFERS="$d/flatbuffers"
    -DPTHREADPOOL_SOURCE_DIR="$d/pthreadpool"
    -DTFLITE_ENABLE_XNNPACK=ON -DXNNPACK_ENABLE_ASSEMBLY=OFF -DTFLITE_KERNEL_TEST=OFF
    -DTFLITE_ENABLE_GPU=OFF -DTFLITE_ENABLE_NNAPI=OFF
    -DXNNPACK_ENABLE_KLEIDIAI=OFF -DXNNPACK_ENABLE_ARM_SME=OFF -DXNNPACK_ENABLE_ARM_SME2=OFF
    -DXNNPACK_ENABLE_AVXVNNIINT8=OFF -DXNNPACK_ENABLE_AVX512AMX=OFF
    -DXNNPACK_ENABLE_AVX512FP16=OFF -DXNNPACK_ENABLE_AVX512BF16=OFF
    -DEIGEN_BUILD_BLAS=OFF -DEIGEN_BUILD_LAPACK=OFF -DEIGEN_BUILD_DEMOS=OFF
  )
}

# TFLite builds the abseil, Eigen, flatbuffers, ruy, cpuinfo, ... it pins and
# installs them with itself (its CMake package needs them exported); in the
# common prefix they overwrote the abseil, eigen, flatbuffers, ... components
# (abseil 2308 headers and dev links over 20240722). It gets a prefix of its
# own instead, as ROS does, with $ORIGIN as the run path so its libraries find
# the copies beside them: /usr/local/opt/tensorflow-lite (link with
# -L.../opt/tensorflow-lite/lib, or point CMake at its lib/cmake).
TFL_PREFIX="$PREFIX/opt/tensorflow-lite"
do_configure() {
  # The defines qnx-ports' build passes too: farmhash otherwise looks for
  # <endian.h>, which QNX does not have. CFLAGS/CXXFLAGS add to the
  # toolchain's flags (CMAKE_*_FLAGS_INIT) rather than replacing them.
  # RUY_ENABLE_INSTALL, ABSL_ENABLE_INSTALL, EIGEN_BUILD_CMAKE_PACKAGE: off for
  # subprojects by default;
  # TFLite's CMake package needs their targets exported.
  _tfl_host_flatc || { echo "host flatc build failed"; return 1; }
  _tfl_common_args
  _tfl_private_names > "$B/qnx-private-names.cmake" || return 1
  CFLAGS="-DFARMHASH_LITTLE_ENDIAN -D__LITTLE_ENDIAN__" CXXFLAGS="-DFARMHASH_LITTLE_ENDIAN -D__LITTLE_ENDIAN__" \
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_PROJECT_tensorflow-lite_INCLUDE="$B/qnx-private-names.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$TFL_PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_INSTALL_RPATH='$ORIGIN' -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DTFLITE_ENABLE_INSTALL=ON -DABSL_ENABLE_INSTALL=ON -DRUY_ENABLE_INSTALL=ON -DEIGEN_BUILD_CMAKE_PACKAGE=ON \
    -DBUILD_SHARED_LIBS=ON -DFLATBUFFERS_BUILD_TESTS=OFF \
    "${TFL_ARGS[@]}" \
    -DPython3_EXECUTABLE=/usr/bin/python3
}
do_build() { cmake --build "$B" -j"$(nproc)"; }
# TFLite's XNNPACK, pthreadpool and farmhash are shared libraries with the
# file names -- and sonames -- of the xnnpack, pthreadpool and farmhash
# components, which are other versions of the same code. QNX's loader puts
# LD_LIBRARY_PATH ahead of a library's own run path (DT_RPATH or DT_RUNPATH),
# so with /usr/local/lib on it TFLite would load those instead. TFLite's are
# renamed libtflite-<name>.so, after its CMakeLists has created them (a
# deferred call, from a project include). Linking them statically instead is
# refused by TFLite's exported CMake package.
_tfl_private_names() {
  cat <<'EOF'
function(_qnx_private_names)
  foreach(t XNNPACK pthreadpool farmhash)
    if(TARGET ${t})
      set_target_properties(${t} PROPERTIES OUTPUT_NAME "tflite-${t}")
    endif()
  endforeach()
endfunction()
cmake_language(DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL _qnx_private_names)
EOF
}
# XNNPACK installs its library itself now (libtflite-XNNPACK.so, with the
# install run path already: CMAKE_BUILD_WITH_INSTALL_RPATH). The copy from the
# build tree is kept for the case that its install rule is skipped; without
# the library in the prefix nothing can link libtensorflow-lite.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  [ -e "$STAGE$TFL_PREFIX/lib/libtflite-XNNPACK.so" ] || \
    find "$B" -name 'libtflite-XNNPACK.so*' -exec cp -a {} "$STAGE$TFL_PREFIX/lib/" \;
  # Everything libtensorflow-lite names must be beside it.
  local f
  for f in libtensorflow-lite.so libtflite-XNNPACK.so libtflite-pthreadpool.so libtflite-farmhash.so libfft2d_fftsg2d.so; do
    [ -e "$STAGE$TFL_PREFIX/lib/$f" ] || { echo "not installed: $f"; return 1; }
  done
}
