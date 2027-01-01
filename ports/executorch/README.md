# executorch 1.7.0

> On-device inference runtime for PyTorch models (ExecuTorch)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/pytorch/executorch.git (tag `v1.7.0`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_executorch`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `executorch` (programs, shared libraries, run-time data) and `executorch-dev` (headers, pkg-config/CMake files, static libraries; needs `executorch`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`executorch`](https://openqnx.github.io/oss/package/x86_64/executorch.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/executorch.html)) · [`executorch-dev`](https://openqnx.github.io/oss/package/x86_64/executorch-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/executorch-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add executorch` (dependencies come along); one version: `apk add executorch=<version>` | `apk del executorch` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install executorch` (dependencies first) | `oss-get remove executorch` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`executorch-dev` the same way, by its own name (`apk add executorch-dev`, `oss-get install executorch-dev`, by hand with its own file and list `executorch-dev.list`); remove it before `executorch`, which it needs.

```sh
# on the QNX target, as root
apk add executorch executorch-dev
apk add qnx-test-executorch && /usr/local/bin/qnx-port-tests/test_executorch    # its on-target test, from tests-8.0.6-<arch>
apk del executorch executorch-dev qnx-test-executorch
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/executorch.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/executorch.list
rm var/lib/manual/executorch.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild executorch` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.7.0 --recurse-submodules --shallow-submodules \
    https://github.com/pytorch/executorch.git src/executorch
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/executorch < ports/executorch/patches/0001-isnan-override-half-bfloat16.patch
```

**[`0001-isnan-override-half-bfloat16.patch`](patches/0001-isnan-override-half-bfloat16.patch)** — portable kernels: isnan_override() for Half and BFloat16 without a std::isnan overload.

> isnan_override() calls std::isnan() for every type that is not an integer,
> which includes the class types c10::Half and c10::BFloat16 (amax, amin,
> argmax, argmin, max, min, relu, sign, topk ... are instantiated for them).
> That compiles where the C++ library declares std::isnan(float) as an
> ordinary function, to which the class converts. The libc++ of QNX SDP 8.0
> declares std::isnan only as templates constrained to arithmetic types, so
> no overload is viable: "no matching function for call to
> 'isnan(c10::Half&)'". Such types are converted to float first; the result
> is the same, a half or bfloat16 NaN converts to a float NaN.

Touches: `kernels/portable/cpu/util/math_util.h` · Upstream status: Pending

More QNX changes, outside the main source tree:

- [`deps/`](deps/) — 4 patches for dependencies the build fetches itself (applied by the recipe)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/executorch; B=build/$QNX_ARCH/executorch; mkdir -p $B
```

```bash
do_patch() {
  local d p sub
  for d in "$RECIPE_DIR/executorch/deps"/*/; do
    d=$(basename "$d"); sub=""
    for p in $ET_SUBMODULES; do [ "${p##*/}" = "$d" ] && sub=$p; done
    [ -n "$sub" ] && [ -d "$SRCROOT/$sub" ] || { echo "deps/$d: no such submodule"; return 1; }
    for p in "$RECIPE_DIR/executorch/deps/$d"/*.patch; do
      echo "-- patch $sub: $(basename "$p")"
      patch -p1 -d "$SRCROOT/$sub" < "$p" || return 1
    done
  done
}
```

```bash
do_configure() {
  local H="$BUILD_DIR/host/executorch-$VERSION"
  mkdir -p "$H"
  _et_host_flatc "$H" || { echo "host flatc build failed"; return 1; }
  _et_host_torch "$H" || { echo "PyTorch $ET_TORCH_REF generator/headers not available"; return 1; }
  # CMAKE_C_FLAGS / CMAKE_CXX_FLAGS replace the toolchain's defaults, which
  # put <stage>/include on every compile line with -isystem. ExecuTorch adds
  # the include directory of its bundled XNNPACK with -isystem too, later on
  # the command line, so the xnnpack component's older xnnpack.h (and the
  # staged cpuinfo.h, pthreadpool.h, flatbuffers, gflags) would be found first.
  # Nothing here is meant to come from staging. QNX_PREFIX_MAP_FLAGS is the
  # part of the defaults that is kept (build paths recorded as neutral names).
  #
  # XNNPACK decides by compiler id and version which instruction set
  # extensions the compiler can build, and knows "GNU" and "Clang"; CMake
  # calls qcc "QCC", so none of its limits apply. Given here is what its
  # CMakeLists sets for GCC 12, the SDP's compiler: no AVX-VNNI-INT8, AMX,
  # AVX512-FP16 or AVX512-BF16 kernels (GCC 13 and later).
  # Arm SME/SME2 kernels: GCC 12 cannot build them (-march=...+sme2 is GCC 14)
  # and the cpuinfo QNX layer reports no SME, so they would never be chosen.
  # KleidiAI (Arm): downloaded at configure time and needs SME as well.
  #
  # pthreadpool: condition variables; its other choice is the Linux futex.
  # FLATCC_EXECUTABLE: flatcc generates the ETDump schema code and is used by
  # devtools only, which is off. Named so that the cross build does not build
  # a second host program it never runs (the path is not referenced).
  # EXECUTORCH_ENABLE_LOGGING, _PROGRAM_VERIFICATION: on in upstream's debug
  # builds only. A release build without logging is silent about why a model
  # does not load, and executor_runner then reports nothing but a status
  # code; program verification lets an application ask for a consistency
  # check of a .pte file it does not trust (Program::Verification).
  PYTHONPATH="$H/torch/py" cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$ET_PREFIX" \
    -DCMAKE_C_FLAGS="$QNX_PREFIX_MAP_FLAGS" \
    -DCMAKE_CXX_FLAGS="-std=gnu++17 $QNX_PREFIX_MAP_FLAGS" \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DPYTHON_EXECUTABLE=/usr/bin/python3 \
    -DFLATC_EXECUTABLE="$H/flatc/bin/flatc" \
    -DFLATCC_EXECUTABLE="$H/flatcc-not-built-devtools-are-off" \
    -DEXECUTORCH_BUILD_EXECUTOR_RUNNER=ON \
    -DEXECUTORCH_BUILD_PORTABLE_OPS=ON \
    -DEXECUTORCH_BUILD_KERNELS_OPTIMIZED=ON \
    -DEXECUTORCH_BUILD_XNNPACK=ON \
    -DEXECUTORCH_BUILD_CPUINFO=ON -DEXECUTORCH_BUILD_PTHREADPOOL=ON \
    -DEXECUTORCH_BUILD_EXTENSION_MODULE=ON \
    -DEXECUTORCH_BUILD_EXTENSION_TENSOR=ON \
    -DEXECUTORCH_BUILD_EXTENSION_DATA_LOADER=ON \
    -DEXECUTORCH_BUILD_EXTENSION_FLAT_TENSOR=ON \
    -DEXECUTORCH_BUILD_EXTENSION_NAMED_DATA_MAP=ON \
    -DEXECUTORCH_BUILD_EXTENSION_RUNNER_UTIL=ON \
    -DEXECUTORCH_BUILD_EXTENSION_EVALUE_UTIL=ON \
    -DEXECUTORCH_BUILD_PYBIND=OFF -DEXECUTORCH_BUILD_DEVTOOLS=OFF -DEXECUTORCH_BUILD_TESTS=OFF \
    -DEXECUTORCH_ENABLE_LOGGING=ON -DEXECUTORCH_ENABLE_PROGRAM_VERIFICATION=ON \
    -DEXECUTORCH_XNNPACK_ENABLE_KLEIDI=OFF \
    -DXNNPACK_ENABLE_ARM_SME=OFF -DXNNPACK_ENABLE_ARM_SME2=OFF \
    -DXNNPACK_ENABLE_AVXVNNIINT8=OFF -DXNNPACK_ENABLE_AVX512AMX=OFF -DXNNPACK_ENABLE_AVX512AMXFP16=OFF \
    -DXNNPACK_ENABLE_AVX512FP16=OFF -DXNNPACK_ENABLE_AVX512BF16=OFF \
    -DPTHREADPOOL_SYNC_PRIMITIVE=condvar
}
```

```bash
do_build() {
  PYTHONPATH="$BUILD_DIR/host/executorch-$VERSION/torch/py" cmake --build "$B" -j"$(nproc)"
}
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -D -m 755 "$B/executor_runner" "$STAGE$PREFIX/bin/executor_runner" || return 1
  [ -f "$STAGE$ET_PREFIX/lib/libexecutorch.a" ] && [ -f "$STAGE$ET_PREFIX/lib/libxnnpack_backend.a" ] \
    && [ -f "$STAGE$ET_PREFIX/include/executorch/extension/module/module.h" ]
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- executorch: ExecuTorch, PyTorch's on-device inference runtime (C++ libraries and executor_runner).
- What is built: the core runtime, the portable and the optimized kernel libraries, the XNNPACK delegate, the extensions module, tensor, data_loader, flat_tensor, named_data_map, runner_util, evalue_util and threadpool, and executor_runner. Not built: the Python side (exir, the pip package, pybind), devtools (ETDump, bundled programs), the LLM, training and image extensions, and every other delegate (Vulkan, QNN, Core ML, MPS, OpenVINO, the Arm, Cadence, NXP, MediaTek and Samsung backends): none of them has a QNX target, or they need a vendor SDK. Static libraries, as upstream builds them for every embedded target: the consolidated shared runtime (EXECUTORCH_BUILD_SHARED) is refused by its CMakeLists for anything but Linux, macOS and Windows. Kernels and delegates register themselves from static constructors, so an application links the registration libraries whole (the exported CMake targets carry -Wl,--whole-archive for it). ExecuTorch bundles its third-party code as git submodules at exact commits and builds XNNPACK, cpuinfo, pthreadpool, FXdiv, flatcc, gflags and Eigen's BLAS from them. Its XNNPACK delegate is written against the XNNPACK commit it pins (2026-11), far newer than the xnnpack component, so the bundled copies are used and nothing is taken from staging (no DEPS). Like TensorFlow Lite and PyTorch, which also install libraries of those names, it gets a prefix of its own, /usr/local/opt/executorch; executor_runner, which is linked statically against all of it, goes to /usr/local/bin. Only the submodules this configuration compiles are fetched (the full set also pulls llama.cpp, MLX, the Vulkan headers, buck2 ...).
- deps/<submodule>/*.patch: QNX changes to the bundled third-party code, applied inside the submodule they are named for (cpuinfo has no QNX support; XNNPACK refuses an unknown system name; Eigen's SSE code does not compile with the packet types it chooses for QNX).
- Two things must run on the build machine, and both are tied to this ExecuTorch release, so they are built per version under build/host: flatc. The program and delegate schemas are compiled with flatc, and the generated headers are compiled against third-party/flatbuffers, so it has to be that flatbuffers (not the flatbuffers component's). Upstream builds it in an ExternalProject of the cross build; it is built here once, natively, with the same options, and handed over with FLATC_EXECUTABLE.
- The PyTorch parts of the build. ExecuTorch generates its kernel registration code with PyTorch's torchgen (a Python package) and compiles the optimized kernels against PyTorch's header-only vectorisation headers (ATen/cpu/vec, c10, torch/headeronly). Upstream takes both from the "torch" pip package of the build machine -- also in a cross build -- at the release torch_pin.py names. Here that part of the PyTorch source is fetched at the same release (a sparse checkout, about 17 MB) and laid out the way the pip package is: py/torchgen/                         the generator, plus py/torchgen/packaged/ATen/native/    native_functions.yaml, tags.yaml py/torch/include/{ATen,c10,torch}    the headers py/torch/include/torch/csrc/api/include/ATen/Config.h ATen/Config.h is a file PyTorch's own build generates: which BLAS, MKL, oneDNN and threading backend that PyTorch was built with. The pip package carries the answers of the machine it was built on; here every one is 0, which is the truth for this build -- no PyTorch library is behind these headers, only their inline code is compiled. PYTHONPATH=py then answers ExecuTorch's "where is torch" and "import torchgen" as an installed torch would. Nothing of PyTorch is linked: no dependency on the pytorch component, whose 2.15 headers are also not the release this ExecuTorch is written against.
- The marker names the commit and the set of files taken (h2), so that a change of either rebuilds the directory.
- The code generators run during the build (python -m codegen...): they need the same PYTHONPATH as the configure step.
- ExecuTorch has no install rule for executor_runner (upstream runs it from the build directory). It is a complete program -- every library is linked in statically -- so it is installed to the common bin directory.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH executorch`.

### 5. What it installs

266 files under `/usr/local`, 1 programs.

```
/usr/local/bin/executor_runner
```

The complete list is `stage/<arch>/.manifest/executorch` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa executorch
ls dists/8.0/*/ | grep '^executorch-'
```

This writes `executorch-<ver>-r0.tar.gz` (run time) and `executorch-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add executorch
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/executorch-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/executorch-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_executorch`](../../tests/src/) links executorch the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-executorch`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-executorch
/usr/local/bin/qnx-port-tests/test_executorch
```

```
== executorch ==
  ok   ...
PASS executorch
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_executorch` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_executorch`](../../tests/src/) -- a program linked against executorch the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - kernel libraries registered their operators
   - aten::add.out has a kernel
   - aten::convolution.out has a kernel
   - an unknown operator has none
   - XNNPACK delegate is registered
   - XNNPACK initialises on this CPU
   - an unknown backend is not found
   - threadpool has at least one thread
   - buffer loader: sums are right
   - buffer loader, full verification: sums are right
   - wrong file identifier is refused
   - truncated program is refused
   - program written to a file
   - file loader: sums are right
   - mmap loader: sums are right
   - a missing file is an error
   - Module loads the file
   - Module lists the method
   - method has two inputs, one output
   - Module (file): sums are right
   - an unknown method is an error
   - a missing input is an error
   - inputs of the wrong type are an error
   - Module still right after the errors
   - Module (mmap): sums are right
   - ... and 10 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | executorch 1.7.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/executorch-1.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | executorch 1.7.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/executorch-1.7.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | executorch 1.7.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/executorch-1.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | executorch 1.7.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/executorch-1.7.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.7.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add executorch=<version>`), sources in `ported/executorch/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates executorch`; port one with `scripts/port-update executorch`.

<details><summary>recipe.sh</summary>

```bash
# executorch: ExecuTorch, PyTorch's on-device inference runtime (C++ libraries and executor_runner).
VERSION=1.7.0; GIT=https://github.com/pytorch/executorch.git; REF=v1.7.0
# What is built: the core runtime, the portable and the optimized kernel
# libraries, the XNNPACK delegate, the extensions module, tensor, data_loader,
# flat_tensor, named_data_map, runner_util, evalue_util and threadpool, and
# executor_runner. Not built: the Python side (exir, the pip package, pybind),
# devtools (ETDump, bundled programs), the LLM, training and image
# extensions, and every other delegate (Vulkan, QNN, Core ML, MPS, OpenVINO,
# the Arm, Cadence, NXP, MediaTek and Samsung backends): none of them has a
# QNX target, or they need a vendor SDK.
#
# Static libraries, as upstream builds them for every embedded target: the
# consolidated shared runtime (EXECUTORCH_BUILD_SHARED) is refused by its
# CMakeLists for anything but Linux, macOS and Windows. Kernels and delegates
# register themselves from static constructors, so an application links the
# registration libraries whole (the exported CMake targets carry
# -Wl,--whole-archive for it).
#
# ExecuTorch bundles its third-party code as git submodules at exact commits
# and builds XNNPACK, cpuinfo, pthreadpool, FXdiv, flatcc, gflags and Eigen's
# BLAS from them. Its XNNPACK delegate is written against the XNNPACK commit
# it pins (2026-11), far newer than the xnnpack component, so the bundled
# copies are used and nothing is taken from staging (no DEPS). Like TensorFlow
# Lite and PyTorch, which also install libraries of those names, it gets a
# prefix of its own, /usr/local/opt/executorch; executor_runner, which is
# linked statically against all of it, goes to /usr/local/bin.
#
# Only the submodules this configuration compiles are fetched (the full set
# also pulls llama.cpp, MLX, the Vulkan headers, buck2 ...).
ET_SUBMODULES="third-party/json third-party/gflags third-party/flatbuffers third-party/flatcc
  third-party/pocketfft kernels/optimized/third-party/eigen
  backends/xnnpack/third-party/XNNPACK backends/xnnpack/third-party/cpuinfo
  backends/xnnpack/third-party/pthreadpool backends/xnnpack/third-party/FXdiv"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  # shellcheck disable=SC2086
  git -C "$SRCROOT" submodule update -q --init --depth 1 $ET_SUBMODULES
}
# deps/<submodule>/*.patch: QNX changes to the bundled third-party code,
# applied inside the submodule they are named for (cpuinfo has no QNX
# support; XNNPACK refuses an unknown system name; Eigen's SSE code does not
# compile with the packet types it chooses for QNX).
do_patch() {
  local d p sub
  for d in "$RECIPE_DIR/executorch/deps"/*/; do
    d=$(basename "$d"); sub=""
    for p in $ET_SUBMODULES; do [ "${p##*/}" = "$d" ] && sub=$p; done
    [ -n "$sub" ] && [ -d "$SRCROOT/$sub" ] || { echo "deps/$d: no such submodule"; return 1; }
    for p in "$RECIPE_DIR/executorch/deps/$d"/*.patch; do
      echo "-- patch $sub: $(basename "$p")"
      patch -p1 -d "$SRCROOT/$sub" < "$p" || return 1
    done
  done
}
BUILDSYS=custom
ET_PREFIX="$PREFIX/opt/executorch"

# Two things must run on the build machine, and both are tied to this
# ExecuTorch release, so they are built per version under build/host:
#
# flatc. The program and delegate schemas are compiled with flatc, and the
# generated headers are compiled against third-party/flatbuffers, so it has to
# be that flatbuffers (not the flatbuffers component's). Upstream builds it
# in an ExternalProject of the cross build; it is built here once, natively,
# with the same options, and handed over with FLATC_EXECUTABLE.
_et_host_flatc() {
  local H=$1
  [ -x "$H/flatc/bin/flatc" ] && return 0
  rm -rf "$H/flatc" "$H/flatc-build"
  env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS cmake -S "$S/third-party/flatbuffers" -B "$H/flatc-build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$H/flatc" \
    -DFLATBUFFERS_BUILD_FLATC=ON -DFLATBUFFERS_INSTALL=ON -DFLATBUFFERS_BUILD_FLATHASH=OFF \
    -DFLATBUFFERS_BUILD_FLATLIB=OFF -DFLATBUFFERS_BUILD_TESTS=OFF \
    -DCMAKE_CXX_FLAGS="-DFLATBUFFERS_MAX_ALIGNMENT=1024" \
    && cmake --build "$H/flatc-build" -j"$(nproc)" && cmake --install "$H/flatc-build" || return 1
  [ -x "$H/flatc/bin/flatc" ]
}
# The PyTorch parts of the build. ExecuTorch generates its kernel registration
# code with PyTorch's torchgen (a Python package) and compiles the optimized
# kernels against PyTorch's header-only vectorisation headers (ATen/cpu/vec,
# c10, torch/headeronly). Upstream takes both from the "torch" pip package of
# the build machine -- also in a cross build -- at the release torch_pin.py
# names. Here that part of the PyTorch source is fetched at the same release
# (a sparse checkout, about 17 MB) and laid out the way the pip package is:
#   py/torchgen/                         the generator, plus
#   py/torchgen/packaged/ATen/native/    native_functions.yaml, tags.yaml
#   py/torch/include/{ATen,c10,torch}    the headers
#   py/torch/include/torch/csrc/api/include/ATen/Config.h
# ATen/Config.h is a file PyTorch's own build generates: which BLAS, MKL,
# oneDNN and threading backend that PyTorch was built with. The pip package
# carries the answers of the machine it was built on; here every one is 0,
# which is the truth for this build -- no PyTorch library is behind these
# headers, only their inline code is compiled.
# PYTHONPATH=py then answers ExecuTorch's "where is torch" and "import
# torchgen" as an installed torch would. Nothing of PyTorch is linked: no
# dependency on the pytorch component, whose 2.15 headers are also not the
# release this ExecuTorch is written against.
ET_TORCH_REF=v2.16.0                                       # torch_pin.py: TORCH_VERSION
ET_TORCH_COMMIT=27e20e8715c941909a0fabc8d9efb408936a04b1   # what that tag is
# The marker names the commit and the set of files taken (h2), so that a
# change of either rebuilds the directory.
_et_host_torch() {
  local H=$1 T=$1/torch
  [ -f "$T/.ok-$ET_TORCH_COMMIT-h2" ] && return 0
  rm -rf "$T"; mkdir -p "$T"
  git clone -q --depth 1 --filter=blob:none --sparse --branch "$ET_TORCH_REF" \
      https://github.com/pytorch/pytorch.git "$T/src" || return 1
  [ "$(git -C "$T/src" rev-parse HEAD)" = "$ET_TORCH_COMMIT" ] || { echo "PyTorch $ET_TORCH_REF is not $ET_TORCH_COMMIT"; return 1; }
  git -C "$T/src" sparse-checkout set --no-cone '/torchgen/' '/c10/' '/torch/headeronly/' '/aten/src/ATen/cpu/' \
      '/aten/src/ATen/*.h' '/aten/src/ATen/Config.h.in' '/aten/src/ATen/core/*.h' \
      '/aten/src/ATen/native/*.h' '/aten/src/ATen/native/cpu/*.h' \
      '/aten/src/ATen/native/native_functions.yaml' '/aten/src/ATen/native/tags.yaml' \
      '/aten/src/ATen/native/quantized/AffineQuantizerBase.h' || return 1
  mkdir -p "$T/py/torch/include/torch/csrc/api/include/ATen" \
    && sed 's/@[A-Za-z0-9_]*@/0/' "$T/src/aten/src/ATen/Config.h.in" > "$T/py/torch/include/torch/csrc/api/include/ATen/Config.h" \
    && ! grep -q '@' "$T/py/torch/include/torch/csrc/api/include/ATen/Config.h" \
    && cp -a "$T/src/torchgen" "$T/py/torchgen" \
    && mkdir -p "$T/py/torchgen/packaged/ATen/native" \
    && cp "$T/src/aten/src/ATen/native/native_functions.yaml" "$T/src/aten/src/ATen/native/tags.yaml" "$T/py/torchgen/packaged/ATen/native/" \
    && ln -s "$T/src/aten/src/ATen" "$T/py/torch/include/ATen" \
    && ln -s "$T/src/c10" "$T/py/torch/include/c10" \
    && ln -s "$T/src/torch/headeronly" "$T/py/torch/include/torch/headeronly" || return 1
  # The generators need PyYAML and typing_extensions in this Python.
  PYTHONPATH="$T/py" /usr/bin/python3 -c 'import torchgen.gen, yaml, typing_extensions' || return 1
  : > "$T/.ok-$ET_TORCH_COMMIT-h2"
}

do_configure() {
  local H="$BUILD_DIR/host/executorch-$VERSION"
  mkdir -p "$H"
  _et_host_flatc "$H" || { echo "host flatc build failed"; return 1; }
  _et_host_torch "$H" || { echo "PyTorch $ET_TORCH_REF generator/headers not available"; return 1; }
  # CMAKE_C_FLAGS / CMAKE_CXX_FLAGS replace the toolchain's defaults, which
  # put <stage>/include on every compile line with -isystem. ExecuTorch adds
  # the include directory of its bundled XNNPACK with -isystem too, later on
  # the command line, so the xnnpack component's older xnnpack.h (and the
  # staged cpuinfo.h, pthreadpool.h, flatbuffers, gflags) would be found first.
  # Nothing here is meant to come from staging. QNX_PREFIX_MAP_FLAGS is the
  # part of the defaults that is kept (build paths recorded as neutral names).
  #
  # XNNPACK decides by compiler id and version which instruction set
  # extensions the compiler can build, and knows "GNU" and "Clang"; CMake
  # calls qcc "QCC", so none of its limits apply. Given here is what its
  # CMakeLists sets for GCC 12, the SDP's compiler: no AVX-VNNI-INT8, AMX,
  # AVX512-FP16 or AVX512-BF16 kernels (GCC 13 and later).
  # Arm SME/SME2 kernels: GCC 12 cannot build them (-march=...+sme2 is GCC 14)
  # and the cpuinfo QNX layer reports no SME, so they would never be chosen.
  # KleidiAI (Arm): downloaded at configure time and needs SME as well.
  #
  # pthreadpool: condition variables; its other choice is the Linux futex.
  # FLATCC_EXECUTABLE: flatcc generates the ETDump schema code and is used by
  # devtools only, which is off. Named so that the cross build does not build
  # a second host program it never runs (the path is not referenced).
  # EXECUTORCH_ENABLE_LOGGING, _PROGRAM_VERIFICATION: on in upstream's debug
  # builds only. A release build without logging is silent about why a model
  # does not load, and executor_runner then reports nothing but a status
  # code; program verification lets an application ask for a consistency
  # check of a .pte file it does not trust (Program::Verification).
  PYTHONPATH="$H/torch/py" cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$ET_PREFIX" \
    -DCMAKE_C_FLAGS="$QNX_PREFIX_MAP_FLAGS" \
    -DCMAKE_CXX_FLAGS="-std=gnu++17 $QNX_PREFIX_MAP_FLAGS" \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DPYTHON_EXECUTABLE=/usr/bin/python3 \
    -DFLATC_EXECUTABLE="$H/flatc/bin/flatc" \
    -DFLATCC_EXECUTABLE="$H/flatcc-not-built-devtools-are-off" \
    -DEXECUTORCH_BUILD_EXECUTOR_RUNNER=ON \
    -DEXECUTORCH_BUILD_PORTABLE_OPS=ON \
    -DEXECUTORCH_BUILD_KERNELS_OPTIMIZED=ON \
    -DEXECUTORCH_BUILD_XNNPACK=ON \
    -DEXECUTORCH_BUILD_CPUINFO=ON -DEXECUTORCH_BUILD_PTHREADPOOL=ON \
    -DEXECUTORCH_BUILD_EXTENSION_MODULE=ON \
    -DEXECUTORCH_BUILD_EXTENSION_TENSOR=ON \
    -DEXECUTORCH_BUILD_EXTENSION_DATA_LOADER=ON \
    -DEXECUTORCH_BUILD_EXTENSION_FLAT_TENSOR=ON \
    -DEXECUTORCH_BUILD_EXTENSION_NAMED_DATA_MAP=ON \
    -DEXECUTORCH_BUILD_EXTENSION_RUNNER_UTIL=ON \
    -DEXECUTORCH_BUILD_EXTENSION_EVALUE_UTIL=ON \
    -DEXECUTORCH_BUILD_PYBIND=OFF -DEXECUTORCH_BUILD_DEVTOOLS=OFF -DEXECUTORCH_BUILD_TESTS=OFF \
    -DEXECUTORCH_ENABLE_LOGGING=ON -DEXECUTORCH_ENABLE_PROGRAM_VERIFICATION=ON \
    -DEXECUTORCH_XNNPACK_ENABLE_KLEIDI=OFF \
    -DXNNPACK_ENABLE_ARM_SME=OFF -DXNNPACK_ENABLE_ARM_SME2=OFF \
    -DXNNPACK_ENABLE_AVXVNNIINT8=OFF -DXNNPACK_ENABLE_AVX512AMX=OFF -DXNNPACK_ENABLE_AVX512AMXFP16=OFF \
    -DXNNPACK_ENABLE_AVX512FP16=OFF -DXNNPACK_ENABLE_AVX512BF16=OFF \
    -DPTHREADPOOL_SYNC_PRIMITIVE=condvar
}
# The code generators run during the build (python -m codegen...): they need
# the same PYTHONPATH as the configure step.
do_build() {
  PYTHONPATH="$BUILD_DIR/host/executorch-$VERSION/torch/py" cmake --build "$B" -j"$(nproc)"
}
# ExecuTorch has no install rule for executor_runner (upstream runs it from
# the build directory). It is a complete program -- every library is linked
# in statically -- so it is installed to the common bin directory.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -D -m 755 "$B/executor_runner" "$STAGE$PREFIX/bin/executor_runner" || return 1
  [ -f "$STAGE$ET_PREFIX/lib/libexecutorch.a" ] && [ -f "$STAGE$ET_PREFIX/lib/libxnnpack_backend.a" ] \
    && [ -f "$STAGE$ET_PREFIX/include/executorch/extension/module/module.h" ]
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
