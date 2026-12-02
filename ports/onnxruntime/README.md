# onnxruntime 1.20.1

> Cross-platform machine learning inference engine for ONNX models

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/microsoft/onnxruntime.git (tag `v1.20.1`) |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`protobuf`](../protobuf/) |
| Run-time dependencies | [`libiconv`](../libiconv/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_onnxruntime`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `onnxruntime` (programs, shared libraries, run-time data) and `onnxruntime-dev` (headers, pkg-config/CMake files, static libraries; needs `onnxruntime`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`onnxruntime`](https://openqnx.github.io/oss/package/x86_64/onnxruntime.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/onnxruntime.html)) · [`onnxruntime-dev`](https://openqnx.github.io/oss/package/x86_64/onnxruntime-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/onnxruntime-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add onnxruntime` (dependencies come along); one version: `apk add onnxruntime=<version>` | `apk del onnxruntime` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install onnxruntime` (dependencies first) | `oss-get remove onnxruntime` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`onnxruntime-dev` the same way, by its own name (`apk add onnxruntime-dev`, `oss-get install onnxruntime-dev`, by hand with its own file and list `onnxruntime-dev.list`); remove it before `onnxruntime`, which it needs.

```sh
# on the QNX target, as root
apk add onnxruntime onnxruntime-dev
apk add qnx-test-onnxruntime && /usr/local/bin/qnx-port-tests/test_onnxruntime    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del onnxruntime onnxruntime-dev qnx-test-onnxruntime
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/onnxruntime.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/onnxruntime.list
rm var/lib/manual/onnxruntime.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild onnxruntime` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild protobuf
```

<details><summary>Full build chain (3)</summary>

[`abseil`](../abseil/) [`protobuf`](../protobuf/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.20.1 --recurse-submodules --shallow-submodules \
    https://github.com/microsoft/onnxruntime.git src/onnxruntime
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/onnxruntime < ports/onnxruntime/patches/0001-qnx-platform-fixes.patch
patch -p1 -d src/onnxruntime < ports/onnxruntime/patches/0002-mlas-gemm-kernels-no-divide.patch
```

**[`0001-qnx-platform-fixes.patch`](patches/0001-qnx-platform-fixes.patch)** — ONNX Runtime: QNX platform fixes.

> - path_lib.h: QNX's dirent has d_type but no DT_* values; classify entries with
>   stat(), as the AIX path does.
> - logging.cc, env.cc: no <sys/syscall.h> or SYS_gettid on QNX.
> - threadpool.cc: cpuinfo has no linux_id on QNX; use the logical CPU index,
>   which is also the ThreadCtl() run-mask bit. There is no "current CPU" call;
>   report it as unknown (it only labels profiler output).
> - stacktrace.cc: no <execinfo.h> backtrace() on QNX.
> - cmake: qcc does not accept -Xlinker; use -Wl, for the version script.

Touches: `onnxruntime/core/platform/path_lib.h`, `onnxruntime/core/common/logging/logging.cc`, `onnxruntime/core/platform/posix/env.cc`, `onnxruntime/core/common/threadpool.cc`, `onnxruntime/core/platform/posix/stacktrace.cc`, `cmake/onnxruntime.cmake` … · Upstream status: QNX-specific

**[`0002-mlas-gemm-kernels-no-divide.patch`](patches/0002-mlas-gemm-kernels-no-divide.patch)** — MLAS x86_64 GEMM kernels: element counts without "/" (wrong results on QNX).

> The assembly SGEMM/DGEMM kernels (FMA3, AVX, AVX512F) take the number of
> elements per vector register from
>     .equ .LFgemmYmmElementCount, 32 / .LFgemmElementSize
> For x86 ELF targets other than Linux -- QNX among them -- the GNU assembler
> treats "/" as the start of a comment unless it is run with --divide. It
> gave no diagnostic: the three counts became 16, 32 and 64 instead of 4, 8
> and 16 (float), so the kernels compared and stepped the column count with
> the wrong constants. Every float or double matrix product with 16 or more
> columns that goes through these kernels (MatMul, Gemm, Conv, ...) returned
> unwritten or wrong output; with fewer columns only the masked tail path
> runs, which is why small cases passed. Found with Piper: a VITS voice
> failed in a different node on each run (GatherElements rank, Reshape) or
> produced garbage audio; a bare MatMul 16x16 * 16x16 is already wrong.
>
> The same values written with the shift count the kernels already define
> (.LFgemmElementShift), which every assembler evaluates: the object code is
> then byte for byte what the Linux assembler produces from the original
> source (checked for the six kernels). No other MLAS x86_64 source file
> uses "/" in an expression. aarch64 is not affected.

Touches: `onnxruntime/core/mlas/lib/x86_64/FgemmKernelCommon.h` · Upstream status: Pending (not QNX-specific: any gas target where "/" is a comment character)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/onnxruntime; B=build/$QNX_ARCH/onnxruntime; mkdir -p $B
```

```bash
do_configure() {
  local PBSRC="$SRC_DIR/protobuf-host-$ORT_PROTOBUF_REF"
  local PBB="$BUILD_DIR/host/protobuf-$ORT_PROTOBUF_REF"
  [ -d "$PBSRC" ] || git clone -q --depth 1 -b "$ORT_PROTOBUF_REF" \
      https://github.com/protocolbuffers/protobuf.git "$PBSRC"
  local PBROOT="$PBSRC"; [ -f "$PBSRC/CMakeLists.txt" ] || PBROOT="$PBSRC/cmake"
  if [ ! -e "$PBB/protoc" ]; then
    ( unset CC CXX
      cmake -S "$PBROOT" -B "$PBB" -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_BUILD_SHARED_LIBS=OFF \
        -Dprotobuf_WITH_ZLIB=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5 )
    cmake --build "$PBB" -j"$(nproc)" --target protoc
  fi
  # ORT vendors abseil 20240722.0, which needs the same libc++ fix gRPC did:
  # MaskedPointer has no default constructor, and libc++'s std::atomic<T>
  # requires one. FetchContent pulls abseil during configure, too late for the
  # driver's patch step -- so stage a pre-patched checkout and point ORT at it.
  local ABSL="$SRC_DIR/abseil-ort-20240722.0"
  if [ ! -d "$ABSL" ]; then
    git clone -q --depth 1 -b 20240722.0 https://github.com/abseil/abseil-cpp.git "$ABSL"
    patch -p1 -d "$ABSL" < "$RECIPE_DIR/onnxruntime/files/absl-maskedpointer.patch"
  fi

  # ORT pins Eigen to a post-3.4.0 master commit that has the
  # min<PropagateNaN>() overloads its CPU kernels call. Left to find_package, it
  # picks up the workspace's Eigen 3.4.0 from staging instead and those overloads
  # do not exist. Pin it explicitly to the commit cmake/deps.txt names.
  local EIGEN_SHA=e7248b26a1ed53fa030c5c459f7ea095dfd276ac
  local EIGENDIR="$SRC_DIR/eigen-ort-$EIGEN_SHA"
  if [ ! -d "$EIGENDIR" ]; then
    mkdir -p "$EIGENDIR"
    local tb="$DIST_DIR/eigen-$EIGEN_SHA.tar.gz"
    [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" \
      "https://gitlab.com/libeigen/eigen/-/archive/$EIGEN_SHA/eigen-$EIGEN_SHA.tar.gz"
    tar xf "$tb" -C "$EIGENDIR" --strip-components=1
  fi

  local HOST_PROTOC
  HOST_PROTOC=$(find "$PBB" \( -type f -o -type l \) -name "protoc*" -perm -u+x 2>/dev/null | head -1)
  [ -x "$HOST_PROTOC" ] || { echo "host protoc $ORT_PROTOBUF_REF build failed"; return 1; }
  echo "using host protoc: $HOST_PROTOC ($("$HOST_PROTOC" --version 2>&1))"
  # -Wno-error=maybe-uninitialized: GCC raises a known false positive inside
  # Abseil's SwissTable (raw_hash_set.h, ABSL_SWISSTABLE_IGNORE_UNINITIALIZED_
  # RETURN); ORT builds with -Werror, so the warning has to be demoted.
  # onnxruntime_ENABLE_CPUINFO=OFF: ORT marks cpuinfo supported for any aarch64
  # or x86_64 target without checking the OS, but pytorch_cpuinfo has no QNX
  # backend -- it builds with CPUINFO_SUPPORTED_PLATFORM=0, i.e. an empty
  # library, and the link fails on cpuinfo_initialize / cpuinfo_get_cores_count.
  # Turning it off puts ORT on its hardware_concurrency()/sysconf fallback.
  # CMAKE_DISABLE_FIND_PACKAGE_Eigen3: onnxruntime_external_deps.cmake calls
  # find_package(Eigen3 CONFIG) and, when it succeeds, takes that target's
  # include dirs -- which is how the staging Eigen 3.4.0 kept winning over the
  # commit ORT pins. Disabling the search sends ORT down its own eigen.cmake.
  cmake -S "$S/cmake" -B "$B" -G Ninja \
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
    -DCMAKE_C_FLAGS="" \
    -DCMAKE_CXX_FLAGS="-std=gnu++17 -Wno-error=maybe-uninitialized" \
    -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=NEVER \
    -DFETCHCONTENT_SOURCE_DIR_ABSEIL_CPP="$ABSL" \
    -DCMAKE_DISABLE_FIND_PACKAGE_Eigen3=ON \
    -Donnxruntime_USE_PREINSTALLED_EIGEN=ON \
    -Deigen_SOURCE_PATH="$EIGENDIR"
    # ^ FetchContent otherwise satisfies protobuf via find_package, which hits
    # the workspace's protobuf 29.3 in staging -- while ORT still generates its
    # ONNX sources with the protoc it pins at 21.12. The two disagree and the
    # generated headers compile against the wrong runtime. NEVER forces ORT to
    # vendor every dependency at the versions in cmake/deps.txt, the combination
    # upstream actually tests.
    # ^ deliberately drops the toolchain's global -I<stage>/include for this
    # package. ORT vendors its own protobuf 21.12 via FetchContent, but the
    # workspace staging area holds protobuf 29.3 headers, and CMAKE_CXX_FLAGS is
    # placed ahead of target include directories on the command line -- so the
    # 29.3 headers shadow ORT's, leaving its 21.12 gencode compiling against the
    # wrong runtime (incomplete onnx::TensorProto and friends).
}
```

```bash
do_build()   { cmake --build "$B" -j"$(nproc)"; }
```

```bash
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ORT's CMake lives in cmake/, not the repo root, and it runs protoc during the build to generate the ONNX schema sources -- so a host protoc is required. ORT pins protobuf v21.12 (cmake/deps.txt) and generates its ONNX sources with it. Handing it the workspace's protoc (29.3) produces gencode the fetched 21.12 runtime rejects: "Protobuf C++ gencode is built with an incompatible version of Protobuf C++ headers/runtime". So build a *host* protoc at exactly 21.12.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH onnxruntime`.

### 5. What it installs

20 files under `/usr/local`: 4 shared-library entries, 11 headers.

```
/usr/local/lib/libonnxruntime.so
/usr/local/lib/libonnxruntime.so.1
/usr/local/lib/libonnxruntime.so.1.20.1
/usr/local/lib/libonnxruntime_providers_shared.so
```

The complete list is `stage/<arch>/.manifest/onnxruntime` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa onnxruntime
ls dists/8.0/*/ | grep '^onnxruntime-'
```

This writes `onnxruntime-<ver>-r0.tar.gz` (run time) and `onnxruntime-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add onnxruntime
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/onnxruntime-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/onnxruntime-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_onnxruntime`](../../tests/src/) links onnxruntime the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-onnxruntime`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-onnxruntime
/usr/local/bin/qnx-port-tests/test_onnxruntime
```

```
== onnxruntime ==
  ok   ...
PASS onnxruntime
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_onnxruntime` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_onnxruntime`](../../tests/src/) -- a program linked against onnxruntime the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - create Env
   - SessionOptions configured
   - CreateCpu MemoryInfo
   - CreateTensor yields a tensor
   - tensor element count
   - tensor shape round trip
   - tensor data readback
   - at least one execution provider
   - MatMul model from memory: 13 float products, 1x1 to 192x192 and 100x300x50, equal a plain loop
   - the same products in double
   - and with 4 intra-op threads

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | onnxruntime 1.20.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/onnxruntime-1.20.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | onnxruntime 1.20.1-r1 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/aarch64le/onnxruntime-1.20.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | onnxruntime 1.20.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/onnxruntime-1.20.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | onnxruntime 1.20.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/onnxruntime-1.20.1-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | onnxruntime 1.20.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/onnxruntime-1.20.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | onnxruntime 1.20.1-r1 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/x86_64/onnxruntime-1.20.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | onnxruntime 1.20.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/onnxruntime-1.20.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | onnxruntime 1.20.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/onnxruntime-1.20.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.20.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add onnxruntime=<version>`), sources in `ported/onnxruntime/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates onnxruntime`; port one with `scripts/port-update onnxruntime`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.20.1; GIT=https://github.com/microsoft/onnxruntime.git; REF=v1.20.1
DEPS="protobuf"
BUILDSYS=custom
# ORT's CMake lives in cmake/, not the repo root, and it runs protoc during the
# build to generate the ONNX schema sources -- so a host protoc is required.
# ORT pins protobuf v21.12 (cmake/deps.txt) and generates its ONNX sources with
# it. Handing it the workspace's protoc (29.3) produces gencode the fetched 21.12
# runtime rejects: "Protobuf C++ gencode is built with an incompatible version of
# Protobuf C++ headers/runtime". So build a *host* protoc at exactly 21.12.
ORT_PROTOBUF_REF=v21.12

do_configure() {
  local PBSRC="$SRC_DIR/protobuf-host-$ORT_PROTOBUF_REF"
  local PBB="$BUILD_DIR/host/protobuf-$ORT_PROTOBUF_REF"
  [ -d "$PBSRC" ] || git clone -q --depth 1 -b "$ORT_PROTOBUF_REF" \
      https://github.com/protocolbuffers/protobuf.git "$PBSRC"
  local PBROOT="$PBSRC"; [ -f "$PBSRC/CMakeLists.txt" ] || PBROOT="$PBSRC/cmake"
  if [ ! -e "$PBB/protoc" ]; then
    ( unset CC CXX
      cmake -S "$PBROOT" -B "$PBB" -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_BUILD_SHARED_LIBS=OFF \
        -Dprotobuf_WITH_ZLIB=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5 )
    cmake --build "$PBB" -j"$(nproc)" --target protoc
  fi
  # ORT vendors abseil 20240722.0, which needs the same libc++ fix gRPC did:
  # MaskedPointer has no default constructor, and libc++'s std::atomic<T>
  # requires one. FetchContent pulls abseil during configure, too late for the
  # driver's patch step -- so stage a pre-patched checkout and point ORT at it.
  local ABSL="$SRC_DIR/abseil-ort-20240722.0"
  if [ ! -d "$ABSL" ]; then
    git clone -q --depth 1 -b 20240722.0 https://github.com/abseil/abseil-cpp.git "$ABSL"
    patch -p1 -d "$ABSL" < "$RECIPE_DIR/onnxruntime/files/absl-maskedpointer.patch"
  fi

  # ORT pins Eigen to a post-3.4.0 master commit that has the
  # min<PropagateNaN>() overloads its CPU kernels call. Left to find_package, it
  # picks up the workspace's Eigen 3.4.0 from staging instead and those overloads
  # do not exist. Pin it explicitly to the commit cmake/deps.txt names.
  local EIGEN_SHA=e7248b26a1ed53fa030c5c459f7ea095dfd276ac
  local EIGENDIR="$SRC_DIR/eigen-ort-$EIGEN_SHA"
  if [ ! -d "$EIGENDIR" ]; then
    mkdir -p "$EIGENDIR"
    local tb="$DIST_DIR/eigen-$EIGEN_SHA.tar.gz"
    [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" \
      "https://gitlab.com/libeigen/eigen/-/archive/$EIGEN_SHA/eigen-$EIGEN_SHA.tar.gz"
    tar xf "$tb" -C "$EIGENDIR" --strip-components=1
  fi

  local HOST_PROTOC
  HOST_PROTOC=$(find "$PBB" \( -type f -o -type l \) -name "protoc*" -perm -u+x 2>/dev/null | head -1)
  [ -x "$HOST_PROTOC" ] || { echo "host protoc $ORT_PROTOBUF_REF build failed"; return 1; }
  echo "using host protoc: $HOST_PROTOC ($("$HOST_PROTOC" --version 2>&1))"
  # -Wno-error=maybe-uninitialized: GCC raises a known false positive inside
  # Abseil's SwissTable (raw_hash_set.h, ABSL_SWISSTABLE_IGNORE_UNINITIALIZED_
  # RETURN); ORT builds with -Werror, so the warning has to be demoted.
  # onnxruntime_ENABLE_CPUINFO=OFF: ORT marks cpuinfo supported for any aarch64
  # or x86_64 target without checking the OS, but pytorch_cpuinfo has no QNX
  # backend -- it builds with CPUINFO_SUPPORTED_PLATFORM=0, i.e. an empty
  # library, and the link fails on cpuinfo_initialize / cpuinfo_get_cores_count.
  # Turning it off puts ORT on its hardware_concurrency()/sysconf fallback.
  # CMAKE_DISABLE_FIND_PACKAGE_Eigen3: onnxruntime_external_deps.cmake calls
  # find_package(Eigen3 CONFIG) and, when it succeeds, takes that target's
  # include dirs -- which is how the staging Eigen 3.4.0 kept winning over the
  # commit ORT pins. Disabling the search sends ORT down its own eigen.cmake.
  cmake -S "$S/cmake" -B "$B" -G Ninja \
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
    -DCMAKE_C_FLAGS="" \
    -DCMAKE_CXX_FLAGS="-std=gnu++17 -Wno-error=maybe-uninitialized" \
    -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=NEVER \
    -DFETCHCONTENT_SOURCE_DIR_ABSEIL_CPP="$ABSL" \
    -DCMAKE_DISABLE_FIND_PACKAGE_Eigen3=ON \
    -Donnxruntime_USE_PREINSTALLED_EIGEN=ON \
    -Deigen_SOURCE_PATH="$EIGENDIR"
    # ^ FetchContent otherwise satisfies protobuf via find_package, which hits
    # the workspace's protobuf 29.3 in staging -- while ORT still generates its
    # ONNX sources with the protoc it pins at 21.12. The two disagree and the
    # generated headers compile against the wrong runtime. NEVER forces ORT to
    # vendor every dependency at the versions in cmake/deps.txt, the combination
    # upstream actually tests.
    # ^ deliberately drops the toolchain's global -I<stage>/include for this
    # package. ORT vendors its own protobuf 21.12 via FetchContent, but the
    # workspace staging area holds protobuf 29.3 headers, and CMAKE_CXX_FLAGS is
    # placed ahead of target include directories on the command line -- so the
    # 29.3 headers shadow ORT's, leaving its 21.12 gencode compiling against the
    # wrong runtime (incomplete onnx::TensorProto and friends).
}
do_build()   { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
