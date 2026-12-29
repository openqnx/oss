VERSION=2.16.0; GIT=https://github.com/pytorch/pytorch.git; REF=v2.16.0
# Fetched like any git component, with its submodules. Eigen is no longer one
# of them (2.15 names a release in third_party/eigen_pin.txt and takes it only
# on request): it is used by USE_EIGEN_SPARSE and by the mobile Eigen BLAS
# alone, both off in this build, so it is not fetched.
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  git -C "$SRCROOT" submodule update -q --init --recursive --depth 1
}
# PyTorch as a C++ library (libtorch). No Python bindings, no CUDA/ROCm, CPU
# kernels only. qnx-ports ports 2.3.1 to QNX 8.0 (kept in versions/2.3.1); its
# QNX changes are carried to this release here.
#
# patches/: PyTorch's own QNX changes (qnx-ports/pytorch qnx_v2.3.1), and the
# one for third_party/kineto, which is part of the PyTorch tree since it
# stopped being a submodule.
# deps/<submodule>/*.patch: QNX changes to the third_party submodules, applied
# inside each submodule (qnx-ports/build-files ports/pytorch/patches).
#
# Needs on the build host: CMake 3.27 or later, Python 3.11 or later with
# pyyaml and typing_extensions (the code generators). PyTorch 2.16 is C++20 and
# asks for GCC 11.3 or later; the SDP's compiler is GCC 12.2.
#
# Two generators must run on the build host: SLEEF's helper programs, built
# natively from PyTorch's own third_party copy, and protoc, the protobuf
# component's build-host protoc. libtorch_cpu also links the openblas
# component, which PyTorch's CMake finds on its own.
DEPS="python3 protobuf openblas"
BUILDSYS=custom
do_patch() {
  local d p
  for d in "$RECIPE_DIR/pytorch/deps"/*/; do
    d=$(basename "$d")
    # Only for submodules: inside a directory of the PyTorch tree itself,
    # "git apply" skips every file of the patch and still reports success.
    [ -e "$SRCROOT/third_party/$d/.git" ] || { echo "third_party/$d is not a submodule: its patch belongs in patches/"; return 1; }
    for p in "$RECIPE_DIR/pytorch/deps/$d"/*.patch; do
      echo "-- patch third_party/$d: $(basename "$p")"
      git -C "$SRCROOT/third_party/$d" apply --whitespace=nowarn "$p" || return 1
    done
  done
}
# Like TFLite, PyTorch installs the third_party libraries it builds (cpuinfo,
# fmt, sleef, XNNPACK, pthreadpool, fp16, FXdiv headers) next to itself, over
# the components of those names; it gets its own prefix,
# /usr/local/opt/pytorch. Its libraries find each other there by an absolute
# run path, set in do_install.
PT_PREFIX="$PREFIX/opt/pytorch"
do_configure() {
  local H="$BUILD_DIR/host/pytorch-$VERSION"
  if [ ! -x "$H/sleef/bin/mkrename" ]; then
    env -u CC -u CXX cmake -S "$S/third_party/sleef" -B "$H/sleef" -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -DSLEEF_BUILD_TESTS=OFF -DSLEEF_BUILD_DFT=OFF -DSLEEF_BUILD_QUAD=OFF -DSLEEF_BUILD_GNUABI_LIBS=OFF && ninja -C "$H/sleef" || return 1
  fi
  [ -x "$BUILD_DIR/host/protobuf/protoc" ] || { echo "no host protoc: build the protobuf component first"; return 1; }
  rm -rf "$B/xnnpack-include" && cp -a "$S/third_party/XNNPACK/include" "$B/xnnpack-include" || return 1
  CFLAGS="-I$B/xnnpack-include" CXXFLAGS="-I$B/xnnpack-include" LDFLAGS="-Wl,-rpath,$PT_PREFIX/lib" \
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PT_PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DBUILD_SHARED_LIBS=ON \
    -DBUILD_PYTHON=OFF -DBUILD_TEST=OFF -DBUILD_BINARY=OFF -DBUILD_LITE_INTERPRETER=OFF \
    -DUSE_ROCM=OFF -DUSE_CUDA=OFF -DUSE_ITT=OFF -DUSE_GFLAGS=OFF -DUSE_GLOG=OFF \
    -DUSE_MPI=OFF -DUSE_OPENMP=OFF -DUSE_MKLDNN=OFF -DUSE_NNPACK=OFF \
    -DUSE_NUMPY=OFF -DUSE_BLAS=OFF -DUSE_DISTRIBUTED=OFF -DUSE_KINETO=OFF -DUSE_FBGEMM=OFF \
    -DUSE_XNNPACK=ON -DUSE_EIGEN_SPARSE=OFF \
    -DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE="LINKER:--whole-archive;<LINK_ITEM>;LINKER:--no-whole-archive" \
    -DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE_SUPPORTED=TRUE \
    -DNATIVE_BUILD_DIR="$H/sleef" \
    -DBUILD_CUSTOM_PROTOBUF=OFF -DCAFFE2_CUSTOM_PROTOC_EXECUTABLE="$BUILD_DIR/host/protobuf/protoc" \
    -DProtobuf_PROTOC_EXECUTABLE="$BUILD_DIR/host/protobuf/protoc" \
    -DPython_EXECUTABLE=/usr/bin/python3 $(_pt_noavx) \
    -DCMAKE_DISABLE_FIND_PACKAGE_Backtrace=ON
}
# Options no longer passed, PyTorch 2.16 has none of them: BUILD_CAFFE2,
# USE_OPENCV, USE_LMDB, USE_LEVELDB, PYTHON_EXECUTABLE.
# USE_XNNPACK: on by default up to 2.3.1 and part of this package since; 2.15
# turned the default off, so it is asked for.
# CMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE: 2.15 links static libraries whole
# with $<LINK_LIBRARY:WHOLE_ARCHIVE,...> (cpuinfo into c10, and
# caffe2_interface_library). CMake defines that link feature per platform and
# its QNX platform file does not, which stops the generate step ("Feature
# 'WHOLE_ARCHIVE' ... is not supported"); given here in the GNU ld form CMake
# uses on Linux.
# Protobuf: the protobuf component (29.3) with its build-host protoc, not the
# bundled third_party/protobuf -- generating the ONNX sources with one protoc
# and compiling them against the other's headers failed ("generated by a
# newer version of protoc").
# XNNPACK: a copy of the bundled third_party/XNNPACK headers goes in
# CFLAGS/CXXFLAGS as -I, which is searched ahead of the toolchain's -isystem
# staging directory; otherwise the xnnpack component's newer staged xnnpack.h
# won and its API lacks what PyTorch calls ("'xnn_create_add_nd_qs8' was not
# declared"). A copy, because PyTorch's targets also name third_party/XNNPACK/
# include with -isystem, and GCC ignores a -I for a directory it already has
# as a system one.
# deps/sleef: SLEEF only knows GNU/Clang flags and CMake calls qcc "QCC".
# Backtrace: CMake's FindBacktrace takes QNX's unrelated <backtrace.h> (bt_*
# API) for glibc's and c10 then had no include directory for it; without it
# c10 builds with SUPPORTS_BACKTRACE=0.
# CPU-feature checks (cmake/Modules/FindAVX.cmake): up to 2.3.1 they were
# try_run()s, which a cross build cannot run, and were answered "no" here. In
# 2.15 they only compile, which a cross compiler does whatever CPU the target
# has, and that would add the AVX2/AVX-512 kernels. Their results are given
# instead, as before: no AVX/AVX2/AVX-512 assumed at build time, so the
# generic code paths are compiled in. (The kernels are chosen at run time by
# cpuinfo, and its QNX layer reports AVX2 as present on every x86_64.)
_pt_noavx() {
  local l v n
  for l in C CXX; do for v in AVX AVX2 AVX512; do for n in 1 2 3; do
    printf -- '-D%s_HAS_%s_%s=OFF ' $l $v $n
  done; done; done
}
# -k 0: Ninja goes on after a failed file (and still fails at the end), so one
# run of this long build lists every file that does not compile.
do_build() { cmake --build "$B" -j"$(nproc)" -- -k 0; }
# Run path. PyTorch's CMakeLists sets CMAKE_INSTALL_RPATH to $ORIGIN itself
# (a -D is overridden), and QNX's loader does not expand $ORIGIN: libtorch.so
# found libtorch_cpu.so and libc10.so, and libtorch_cpu.so libc10.so, only
# when something else had already loaded them or LD_LIBRARY_PATH named
# opt/pytorch/lib. So each library gets the absolute run path of where the
# package installs, $PT_PREFIX/lib. chrpath (the build image's) rewrites the
# string in place and cannot make it longer than "$ORIGIN"; the
# -Wl,-rpath,$PT_PREFIX/lib in do_configure's LDFLAGS gives every library
# that path at link time (CMake keeps it when it swaps its build run path for
# $ORIGIN at install), so the string has room, and chrpath then leaves that
# path alone: no $ORIGIN and no build-machine path. The other libraries they
# need (openblas, protobuf, abseil) are in $PREFIX/lib, the loader's own path.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local re="$QNX_HOST/usr/bin/nto$QNX_CPU-readelf" d="$PT_PREFIX/lib" f rp c=0
  for f in "$STAGE$d"/*.so*; do
    [ -f "$f" ] && [ ! -L "$f" ] && "$re" -h "$f" >/dev/null 2>&1 || continue
    chrpath -r "$d" "$f" >/dev/null || { echo "chrpath failed: $f"; return 1; }
    rp=$("$re" -d "$f" | sed -n 's/.*(R\(UN\)\{0,1\}PATH).*\[\(.*\)\]/\2/p')
    [ "$rp" = "$d" ] || { echo "$f: run path '$rp', not $d"; return 1; }
    c=$((c + 1))
  done
  for f in libtorch.so libtorch_cpu.so libc10.so; do
    [ -f "$STAGE$d/$f" ] || { echo "no $f in $STAGE$d"; return 1; }
  done
  echo "-- absolute run path $d in $c libraries"
}
