# tensorflow-lite 2.22.1

> TensorFlow Lite C/C++ runtime for machine learning inference

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/tensorflow/tensorflow.git (tag `v2.22.1`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tflite`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `tensorflow-lite` (programs, shared libraries, run-time data) and `tensorflow-lite-dev` (headers, pkg-config/CMake files, static libraries; needs `tensorflow-lite`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tensorflow-lite`](https://openqnx.github.io/oss/package/x86_64/tensorflow-lite.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tensorflow-lite.html)) · [`tensorflow-lite-dev`](https://openqnx.github.io/oss/package/x86_64/tensorflow-lite-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tensorflow-lite-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tensorflow-lite` (dependencies come along); one version: `apk add tensorflow-lite=<version>` | `apk del tensorflow-lite` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tensorflow-lite` (dependencies first) | `oss-get remove tensorflow-lite` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`tensorflow-lite-dev` the same way, by its own name (`apk add tensorflow-lite-dev`, `oss-get install tensorflow-lite-dev`, by hand with its own file and list `tensorflow-lite-dev.list`); remove it before `tensorflow-lite`, which it needs.

```sh
# on the QNX target, as root
apk add tensorflow-lite tensorflow-lite-dev
apk add qnx-test-tflite && /usr/local/bin/qnx-port-tests/test_tflite    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del tensorflow-lite tensorflow-lite-dev qnx-test-tflite
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tensorflow-lite.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tensorflow-lite.list
rm var/lib/manual/tensorflow-lite.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tensorflow-lite` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v2.22.1 --recurse-submodules --shallow-submodules \
    https://github.com/tensorflow/tensorflow.git src/tensorflow-lite
```

The project lives in the `tensorflow/lite/` subdirectory of the repository.

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/tensorflow-lite < ports/tensorflow-lite/patches/0001-qnx-build.patch
```

**[`0001-qnx-build.patch`](patches/0001-qnx-build.patch)** — TensorFlow Lite: QNX build changes for 2.22.1

> The QNX changes of qnx-ports/tensorflow (its "Add qnx port" series, carried
> for 2.16.1 as 0001-qnx-from-qnx-ports.patch), made again for 2.22.1, whose
> CMake files and package script were reorganised. What is kept, and why:
>
> - tools/evaluation/utils.cc: QNX's struct dirent has no d_type;
>   GetSortedFileNames() asks lstat() whether an entry is a directory.
> - tools/cmake/tensorflow-liteConfig.cmake.in: NEON_2_SSE is a dependency on
>   x86 only; on aarch64 the installed package looked for it and failed.
> - tools/pip_package/build_pip_package_with_cmake.sh: with CMAKE_BUILD_DIR set
>   the script only assembles the wheel from a module that was built before it
>   runs (TENSORFLOW_TARGET=nto: QNX is cross-built with its own toolchain
>   file, which the script's cmake calls cannot express); BUILD_DIR can be
>   given; the build machine's Python, pybind11 and numpy headers are then not
>   looked up.
>
> New for 2.22.1:
>
> - CMakeLists.txt: pthreadpool, XNNPACK and the XNNPACK delegate (a static
>   library of its own now) are linked as build-time dependencies
>   ($<BUILD_INTERFACE:...>). They are built inside this tree and are in no
>   export set, so "install(EXPORT tensorflow-liteTargets)" refused the
>   package; the 2.16.1 port patched an export rule into pthreadpool and
>   XNNPACK instead, which XNNPACK's object-library layout no longer allows.
>   The delegate is linked whole, so its public functions stay in a shared
>   libtensorflow-lite.
> - CMakeLists.txt: the benchmark tool, label_image and their protobuf
>   directories are added only when one of the two tools is asked for or the
>   build is native. They fetch protobuf, build it for the target and run that
>   protoc while building: a cross build stops there.
> - CMakeLists.txt, tools/cmake/modules/*.cmake: with TFLITE_ENABLE_INSTALL the
>   dependencies built in this tree (cpuinfo, Eigen, farmhash, fft2d,
>   flatbuffers, gemmlowp, NEON_2_SSE, ruy) are not added with
>   EXCLUDE_FROM_ALL. That keyword also drops their install rules, and the
>   installed libtensorflow-lite then names libraries (farmhash, fft2d) and its
>   CMake package names packages that are not in the prefix.
> - CMakeLists.txt: the headers of tensorflow/compiler/mlir/lite that the
>   installed tensorflow/lite headers include are installed too (14 files).
>   Without them <tensorflow/lite/core/c/builtin_op_data.h> does not compile
>   from the installed tree.
> - CMakeLists.txt: TF_MINOR_VERSION/TF_PATCH_VERSION said 2.19.0 (left behind
>   upstream); TfLiteVersion() reports the release it is, 2.22.1.
>
> Not carried over: the kernel-test install rules and the re2 pin (the kernel
> tests are not built here), and the PATCH_COMMAND hooks for Eigen, pthreadpool
> and XNNPACK (the recipe fetches and patches those trees itself and hands
> them over with FETCHCONTENT_SOURCE_DIR_* / PTHREADPOOL_SOURCE_DIR).

Touches: `tensorflow/lite/CMakeLists.txt`, `tensorflow/lite/tools/cmake/modules/cpuinfo.cmake`, `tensorflow/lite/tools/cmake/modules/eigen.cmake`, `tensorflow/lite/tools/cmake/modules/farmhash.cmake`, `tensorflow/lite/tools/cmake/modules/fft2d.cmake`, `tensorflow/lite/tools/cmake/modules/flatbuffers.cmake` … · Upstream status: QNX-specific

More QNX changes, outside the main source tree:

- [`deps/`](deps/) — 4 patches for dependencies the build fetches itself (applied by the recipe)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/tensorflow-lite/tensorflow/lite; B=build/$QNX_ARCH/tensorflow-lite; mkdir -p $B
```

```bash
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
```

```bash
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
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)"; }
```

```bash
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
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- TensorFlow Lite (the C/C++ inference runtime, tensorflow/lite). patches/ holds the QNX changes to TensorFlow's own tree (the qnx-ports series, made again for 2.22.1). TFLite's CMake downloads its dependencies at configure time (FetchContent), pinned to exact commits. The ones that need a QNX change, or that something else here needs first, are fetched by do_patch at the commits TensorFlow 2.22.1 pins (tensorflow/lite/tools/cmake/modules, cmake/Download*.cmake), patched from deps/<name>/*.patch and handed to CMake as source directories: - cpuinfo: no QNX support upstream (deps/cpuinfo: the QNX layer, and AVX2/ FMA3 read from CPUID instead of assumed). - XNNPACK: refuses an unknown system name (deps/XNNPACK). - farmhash: the qnx-ports fork's QNX commits (deps/farmhash). - flatbuffers: also the source of the flatc built for the build machine (see _tfl_host_flatc). - abseil-cpp, ruy, pthreadpool, ml_dtypes: unchanged. abseil 20260526.0 builds for QNX as it is (the abseil component does too); the six QNX patches the 2.16.1 port applied to abseil 20230802 are gone. ml_dtypes is fetched without its git submodules: its third_party/eigen is a gitlab.com submodule, and TFLite only uses ml_dtypes' headers, with its own Eigen. The rest (gemmlowp, fft2d, NEON_2_SSE, FP16, FXdiv) is downloaded by CMake.
- name|repository|commit
- abseil 20260526.0 is the tag of that commit; flatbuffers 18724097 is v25.9.23.
- flatc. Since 2.19 the schemas of the XNNPACK delegate's weight cache (and others) are compiled during the build, with the flatbuffers TensorFlow pins, and a cross build must be given a flatc that runs on the build machine (TFLITE_HOST_TOOLS_DIR; configure stops without it). Built here once per flatbuffers commit, natively, from the tree do_patch fetched.
- What both builds of TFLite here (this one and python3-tflite-runtime) pass: the fetched trees, the host flatc, and XNNPACK's instruction sets. XNNPACK decides by compiler id and version which instruction set extensions the compiler can build, and knows "GNU" and "Clang"; CMake calls qcc "QCC", so none of its limits apply. Given here is what its CMakeLists sets for GCC 12, the SDP's compiler: no AVX-VNNI-INT8, AMX, AVX512-FP16 or AVX512-BF16 kernels. Arm SME/SME2: GCC 12 cannot build them, and the cpuinfo QNX layer reports no SME. KleidiAI (Arm) is downloaded at configure time and needs SME as well. Eigen's BLAS/LAPACK/demos: this Eigen builds them by default; TFLite uses the headers. TENSORFLOW_SOURCE_DIR: without it TFLite's CMakeLists clones TensorFlow again (at v2.21.0-rc0, a tag left behind upstream) and compiles the parts outside tensorflow/lite from that other release.
- TFLite builds the abseil, Eigen, flatbuffers, ruy, cpuinfo, ... it pins and installs them with itself (its CMake package needs them exported); in the common prefix they overwrote the abseil, eigen, flatbuffers, ... components (abseil 2308 headers and dev links over 20240722). It gets a prefix of its own instead, as ROS does, with $ORIGIN as the run path so its libraries find the copies beside them: /usr/local/opt/tensorflow-lite (link with -L.../opt/tensorflow-lite/lib, or point CMake at its lib/cmake).
- TFLite's XNNPACK, pthreadpool and farmhash are shared libraries with the file names -- and sonames -- of the xnnpack, pthreadpool and farmhash components, which are other versions of the same code. QNX's loader puts LD_LIBRARY_PATH ahead of a library's own run path (DT_RPATH or DT_RUNPATH), so with /usr/local/lib on it TFLite would load those instead. TFLite's are renamed libtflite-<name>.so, after its CMakeLists has created them (a deferred call, from a project include). Linking them statically instead is refused by TFLite's exported CMake package.
- XNNPACK installs its library itself now (libtflite-XNNPACK.so, with the install run path already: CMAKE_BUILD_WITH_INSTALL_RPATH). The copy from the build tree is kept for the case that its install rule is skipped; without the library in the prefix nothing can link libtensorflow-lite.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tensorflow-lite`.

### 5. What it installs

1970 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/tensorflow-lite` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tensorflow-lite
ls dists/8.0/*/ | grep '^tensorflow-lite-'
```

This writes `tensorflow-lite-<ver>-r0.tar.gz` (run time) and `tensorflow-lite-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tensorflow-lite
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tensorflow-lite-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tensorflow-lite-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tflite`](../../tests/src/) links tensorflow-lite the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tflite`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tflite
/usr/local/bin/qnx-port-tests/test_tflite
```

```
== tensorflow-lite ==
  ok   ...
PASS tensorflow-lite
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tflite` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tflite`](../../tests/src/) -- a program linked against tensorflow-lite the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - builtin ADD kernel registered
   - add 3 tensors
   - set inputs
   - set outputs
   - tensor parameters
   - add ADD node
   - allocate tensors
   - invoke
   - a + b computed

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64 virt, vanilla mkqnximage image | apk:local-dists | tensorflow-lite 2.16.1-r1 | ✅ PASS | 2026-10-30 | [log](../../tests/logs/aarch64le/tensorflow-lite-2.16.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | tensorflow-lite 2.16.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/tensorflow-lite-2.16.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tensorflow-lite 2.16.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/tensorflow-lite-2.16.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tensorflow-lite 2.16.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/tensorflow-lite-2.16.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tensorflow-lite 2.22.1-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/tensorflow-lite-2.22.1-r0.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | tensorflow-lite 2.16.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/tensorflow-lite-2.16.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tensorflow-lite 2.16.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/tensorflow-lite-2.16.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tensorflow-lite 2.16.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/tensorflow-lite-2.16.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tensorflow-lite 2.22.1-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/tensorflow-lite-2.22.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.22.1**. Kept from earlier: `2.16.1` ([recipe and patches](versions/2.16.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tensorflow-lite=<version>`), sources in `ported/tensorflow-lite/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tensorflow-lite`; port one with `scripts/port-update tensorflow-lite`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
