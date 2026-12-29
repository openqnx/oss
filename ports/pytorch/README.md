# pytorch 2.16.0

> PyTorch tensor computation and deep learning library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/pytorch/pytorch.git (tag `v2.16.0`) |
| Build system | custom (see recipe) |
| QNX patches | 4 |
| Build dependencies | [`python3`](../python3/) [`protobuf`](../protobuf/) [`openblas`](../openblas/) |
| Run-time dependencies | [`abseil`](../abseil/) [`openblas`](../openblas/) [`protobuf`](../protobuf/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_torch`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `pytorch` (programs, shared libraries, run-time data) and `pytorch-dev` (headers, pkg-config/CMake files, static libraries; needs `pytorch`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`pytorch`](https://openqnx.github.io/oss/package/x86_64/pytorch.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pytorch.html)) · [`pytorch-dev`](https://openqnx.github.io/oss/package/x86_64/pytorch-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pytorch-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add pytorch` (dependencies come along); one version: `apk add pytorch=<version>` | `apk del pytorch` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install pytorch` (dependencies first) | `oss-get remove pytorch` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`pytorch-dev` the same way, by its own name (`apk add pytorch-dev`, `oss-get install pytorch-dev`, by hand with its own file and list `pytorch-dev.list`); remove it before `pytorch`, which it needs.

```sh
# on the QNX target, as root
apk add pytorch pytorch-dev
apk add qnx-test-torch && /usr/local/bin/qnx-port-tests/test_torch    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del pytorch pytorch-dev qnx-test-torch
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/pytorch.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/pytorch.list
rm var/lib/manual/pytorch.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild pytorch` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (18 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 protobuf openblas
```

<details><summary>Full build chain (18)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.16.0 --recurse-submodules --shallow-submodules \
    https://github.com/pytorch/pytorch.git src/pytorch
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/pytorch < ports/pytorch/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/pytorch < ports/pytorch/patches/0002-kineto-qnx-thread-id.patch
patch -p1 -d src/pytorch < ports/pytorch/patches/0003-typeindex-libcxx-inline-namespace.patch
patch -p1 -d src/pytorch < ports/pytorch/patches/0004-upsample-neon-weights-array.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — PyTorch: QNX changes of qnx-ports/pytorch (branch qnx_v2.3.1), carried to 2.16

> The ten commits of the QNX branch as one diff against PyTorch 2.16.0. What
> each part is for:
>
> - CMakeLists.txt: QNX has no libdl (dlopen is in libc), so "dl" is not put on
>   the link line there.
> - qnnpack (CMakeLists.txt, math.h), cmake/Dependencies.cmake: QNX is accepted as a platform and qcc ("QCC")
>   is treated like GCC; math.h undefines min/max on QNX as it does for MSVC.
> - c10/core/Scalar.h: int64_t is long on 64-bit QNX, as on Linux, so the
>   long long constructor is needed there too.
> - torch/headeronly/macros/Macros.h (2.3.1: c10/macros/Macros.h): QNX has no
>   __assert_fail; the kernel-assert macros call __assert of its <assert.h>,
>   which takes the same arguments. 2.15 has two more such macros than 2.3.1
>   (CUDA_KERNEL_ASSERT_MSG, CUDA_KERNEL_ASSERT_PRINTF); they get the same
>   treatment. c10/test/util/exception_test.cpp: no fixed text is expected from
>   that assertion on QNX.
> - torch/headeronly/util/Half.h, BFloat16.h (2.3.1: c10/util/Half-inl.h,
>   BFloat16-inl.h): an isnan overload for each type on QNX.
> - torch/headeronly/util/complex.h (2.3.1: c10/util/complex.h): std::abs is
>   not taken to be constexpr on QNX although the compiler is GCC (the C++
>   library is libc++).
> - caffe2/CMakeLists.txt: BlasKernel.cpp gets its FP16 -march on aarch64 QNX
>   as on Linux; -Wnonnull is not an error for torch_cpu.
> - torch/csrc/utils/byte_order.h: QNX has no <byteswap.h>; its
>   ENDIAN_SWAP16/32/64 macros are used.
> - test/: on QNX the tests name their model files without the build host's
>   absolute path, backend_interface.cpp is left out of the test backend
>   library, and ATen's basic test is listed with the CUDA tests.
>
> Left out, compared with the 2.3.1 patch: test/edge/CMakeLists.txt and
> tools/setup_helpers/env.py (both files are gone upstream), and the two files
> the QNX branch added for its own build, scripts/build_mobile_qnx_arm.sh and
> qnx_patches/pytorch.patch (a copy of these same changes): they describe the
> 2.3.1 tree and this build does not use them. Since 2.16 also
> aten/src/ATen/CMakeLists.txt (SLEEF is built in every non-Emscripten build
> now; the mobile condition the QNX branch replaced is gone),
> cmake/External/nnpack.cmake and test/mobile/lightweight_dispatch (both
> removed upstream).

Touches: `CMakeLists.txt`, `aten/src/ATen/native/quantized/cpu/qnnpack/CMakeLists.txt`, `aten/src/ATen/native/quantized/cpu/qnnpack/src/qnnpack/math.h`, `aten/src/ATen/test/CMakeLists.txt`, `c10/core/Scalar.h`, `c10/test/util/exception_test.cpp` … · Upstream status: QNX-specific (from qnx-ports)

**[`0002-kineto-qnx-thread-id.patch`](patches/0002-kineto-qnx-thread-id.patch)** — kineto: thread id on QNX

> QNX has neither <sys/syscall.h> nor SYS_gettid; systemThreadId() uses
> gettid() of <process.h> there.
>
> This is the kineto change of qnx-ports/build-files
> (ports/pytorch/patches/v2.3.1/kineto.patch). Up to 2.3.1 kineto was a
> submodule and the change was applied inside it; in 2.15 it was
> third_party/kineto of the PyTorch tree and since 2.16 it is
> torch/csrc/profiler/kineto, so it is a patch of the tree.

Touches: `torch/csrc/profiler/kineto/libkineto/src/ThreadUtil.cpp` · Upstream status: QNX-specific (from qnx-ports)

**[`0003-typeindex-libcxx-inline-namespace.patch`](patches/0003-typeindex-libcxx-inline-namespace.patch)** — TypeIndex: find the string_view alias of libc++ in __PRETTY_FUNCTION__

> fully_qualified_type_name_impl() cuts the text GCC appends for its return
> type, "; std::string_view = ...", and asserts that it is there. QNX's C++
> library is libc++, whose names live in an inline namespace, so GCC writes
> "; std::__2::string_view = std::__2::basic_string_view<char>" and every file
> that asks for a type name stops with "static assertion failed". Search for
> "::string_view = " and go back to the "; std" in front of it: the same
> position as before with libstdc++.
>
>
> ---

Touches: `c10/util/TypeIndex.h` · Upstream status: suitable for upstream (GCC with libc++)

**[`0004-upsample-neon-weights-array.patch`](patches/0004-upsample-neon-weights-array.patch)** — UpSample (NEON): keep the weight vectors in an array, not a std::vector

> std::vector<uint8x16_t>::resize() does not compile for QNX aarch64 in C++20:
> GCC's NEON vector types are none of the kinds of type libc++'s is_object
> knows, so a pointer to one is no bidirectional iterator ("reverse_iterator<It>
> requires It to be a bidirectional iterator"). The buffer is allocated once,
> zero-filled, and only its address is passed on: std::unique_ptr<uint8x16_t[]>
> does the same.
>
>
> ---

Touches: `aten/src/ATen/native/cpu/UpSampleKernelNEONAntialias.h` · Upstream status: suitable for upstream (GCC with libc++)

More QNX changes, outside the main source tree:

- [`deps/`](deps/) — 9 patches for dependencies the build fetches itself (applied by the recipe)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/pytorch; B=build/$QNX_ARCH/pytorch; mkdir -p $B
```

```bash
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
```

```bash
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
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)" -- -k 0; }
```

```bash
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
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Fetched like any git component, with its submodules. Eigen is no longer one of them (2.15 names a release in third_party/eigen_pin.txt and takes it only on request): it is used by USE_EIGEN_SPARSE and by the mobile Eigen BLAS alone, both off in this build, so it is not fetched.
- PyTorch as a C++ library (libtorch). No Python bindings, no CUDA/ROCm, CPU kernels only. qnx-ports ports 2.3.1 to QNX 8.0 (kept in versions/2.3.1); its QNX changes are carried to this release here. patches/: PyTorch's own QNX changes (qnx-ports/pytorch qnx_v2.3.1), and the one for third_party/kineto, which is part of the PyTorch tree since it stopped being a submodule. deps/<submodule>/*.patch: QNX changes to the third_party submodules, applied inside each submodule (qnx-ports/build-files ports/pytorch/patches). Needs on the build host: CMake 3.27 or later, Python 3.11 or later with pyyaml and typing_extensions (the code generators). PyTorch 2.16 is C++20 and asks for GCC 11.3 or later; the SDP's compiler is GCC 12.2. Two generators must run on the build host: SLEEF's helper programs, built natively from PyTorch's own third_party copy, and protoc, the protobuf component's build-host protoc. libtorch_cpu also links the openblas component, which PyTorch's CMake finds on its own.
- Like TFLite, PyTorch installs the third_party libraries it builds (cpuinfo, fmt, sleef, XNNPACK, pthreadpool, fp16, FXdiv headers) next to itself, over the components of those names; it gets its own prefix, /usr/local/opt/pytorch. Its libraries find each other there by an absolute run path, set in do_install.
- Options no longer passed, PyTorch 2.16 has none of them: BUILD_CAFFE2, USE_OPENCV, USE_LMDB, USE_LEVELDB, PYTHON_EXECUTABLE. USE_XNNPACK: on by default up to 2.3.1 and part of this package since; 2.15 turned the default off, so it is asked for. CMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE: 2.15 links static libraries whole with $<LINK_LIBRARY:WHOLE_ARCHIVE,...> (cpuinfo into c10, and caffe2_interface_library). CMake defines that link feature per platform and its QNX platform file does not, which stops the generate step ("Feature 'WHOLE_ARCHIVE' ... is not supported"); given here in the GNU ld form CMake uses on Linux. Protobuf: the protobuf component (29.3) with its build-host protoc, not the bundled third_party/protobuf -- generating the ONNX sources with one protoc and compiling them against the other's headers failed ("generated by a newer version of protoc"). XNNPACK: a copy of the bundled third_party/XNNPACK headers goes in CFLAGS/CXXFLAGS as -I, which is searched ahead of the toolchain's -isystem staging directory; otherwise the xnnpack component's newer staged xnnpack.h won and its API lacks what PyTorch calls ("'xnn_create_add_nd_qs8' was not declared"). A copy, because PyTorch's targets also name third_party/XNNPACK/ include with -isystem, and GCC ignores a -I for a directory it already has as a system one. deps/sleef: SLEEF only knows GNU/Clang flags and CMake calls qcc "QCC". Backtrace: CMake's FindBacktrace takes QNX's unrelated <backtrace.h> (bt_* API) for glibc's and c10 then had no include directory for it; without it c10 builds with SUPPORTS_BACKTRACE=0. CPU-feature checks (cmake/Modules/FindAVX.cmake): up to 2.3.1 they were try_run()s, which a cross build cannot run, and were answered "no" here. In 2.15 they only compile, which a cross compiler does whatever CPU the target has, and that would add the AVX2/AVX-512 kernels. Their results are given instead, as before: no AVX/AVX2/AVX-512 assumed at build time, so the generic code paths are compiled in. (The kernels are chosen at run time by cpuinfo, and its QNX layer reports AVX2 as present on every x86_64.)
- -k 0: Ninja goes on after a failed file (and still fails at the end), so one run of this long build lists every file that does not compile.
- Run path. PyTorch's CMakeLists sets CMAKE_INSTALL_RPATH to $ORIGIN itself (a -D is overridden), and QNX's loader does not expand $ORIGIN: libtorch.so found libtorch_cpu.so and libc10.so, and libtorch_cpu.so libc10.so, only when something else had already loaded them or LD_LIBRARY_PATH named opt/pytorch/lib. So each library gets the absolute run path of where the package installs, $PT_PREFIX/lib. chrpath (the build image's) rewrites the string in place and cannot make it longer than "$ORIGIN"; the -Wl,-rpath,$PT_PREFIX/lib in do_configure's LDFLAGS gives every library that path at link time (CMake keeps it when it swaps its build run path for $ORIGIN at install), so the string has room, and chrpath then leaves that path alone: no $ORIGIN and no build-machine path. The other libraries they need (openblas, protobuf, abseil) are in $PREFIX/lib, the loader's own path.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH pytorch`.

### 5. What it installs

9665 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/pytorch` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa pytorch
ls dists/8.0/*/ | grep '^pytorch-'
```

This writes `pytorch-<ver>-r0.tar.gz` (run time) and `pytorch-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add pytorch
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/pytorch-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/pytorch-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_torch`](../../tests/src/) links pytorch the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-torch`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-torch
/usr/local/bin/qnx-port-tests/test_torch
```

```
== pytorch ==
  ok   ...
PASS pytorch
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_torch` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_torch`](../../tests/src/) -- a program linked against pytorch the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - matmul shape 2x2
   - matmul values
   - sum reduction
   - autograd gradient 2x

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64 virt, vanilla mkqnximage image | apk:local-dists | pytorch 2.3.1-r1 | ✅ PASS | 2026-10-30 | [log](../../tests/logs/aarch64le/pytorch-2.3.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | pytorch 2.3.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/pytorch-2.3.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | pytorch 2.3.1-r2 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/pytorch-2.3.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.3.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/pytorch-2.3.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.3.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/pytorch-2.3.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/pytorch-2.15.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r1 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/aarch64le/pytorch-2.15.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/pytorch-2.15.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/pytorch-2.15.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.16.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/pytorch-2.16.0-r0.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | pytorch 2.3.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/pytorch-2.3.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | pytorch 2.3.1-r2 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/pytorch-2.3.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.3.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/pytorch-2.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.3.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/pytorch-2.3.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/pytorch-2.15.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r1 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/x86_64/pytorch-2.15.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/pytorch-2.15.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.15.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/pytorch-2.15.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pytorch 2.16.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/pytorch-2.16.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.16.0**. Kept from earlier: `2.15.0` ([recipe and patches](versions/2.15.0/)), `2.3.1` ([recipe and patches](versions/2.3.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add pytorch=<version>`), sources in `ported/pytorch/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates pytorch`; port one with `scripts/port-update pytorch`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
