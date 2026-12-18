# python3-tflite-runtime 2.16.1

> TensorFlow Lite Python runtime (tflite_runtime.interpreter)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/tensorflow/tensorflow.git (tag `v2.16.1`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`numpy`](../numpy/) [`pybind11`](../pybind11/) |
| Run-time dependencies | [`python3`](../python3/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_tflite_runtime`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-tflite-runtime`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-tflite-runtime`](https://openqnx.github.io/oss/package/x86_64/python3-tflite-runtime.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-tflite-runtime.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-tflite-runtime` (dependencies come along); one version: `apk add python3-tflite-runtime=<version>` | `apk del python3-tflite-runtime` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-tflite-runtime` (dependencies first) | `oss-get remove python3-tflite-runtime` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-tflite-runtime && /usr/local/bin/qnx-port-tests/test_python3_tflite_runtime    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-tflite-runtime qnx-test-python3-tflite-runtime
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-tflite-runtime.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-tflite-runtime.list
rm var/lib/manual/python3-tflite-runtime.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-tflite-runtime` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 numpy pybind11
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`pybind11`](../pybind11/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.16.1 --recurse-submodules --shallow-submodules \
    https://github.com/tensorflow/tensorflow.git src/python3-tflite-runtime
```

The project lives in the `tensorflow/lite/` subdirectory of the repository.

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-tflite-runtime/tensorflow/lite; B=build/$QNX_ARCH/python3-tflite-runtime; mkdir -p $B
```

```bash
do_patch() {
  local p
  for p in "$RECIPE_DIR/tensorflow-lite/patches"/*.patch; do
    echo "-- patch (tensorflow-lite) $(basename "$p")"
    patch -p1 -d "$SRCROOT" < "$p" || return 1
  done
  _tfl_do_patch
}
```

```bash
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
```

```bash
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
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- tflite_runtime: the Python package of TensorFlow Lite (tflite_runtime. interpreter.Interpreter, the pybind11 module _pywrap_tensorflow_interpreter_ wrapper), built as upstream's tensorflow/lite/tools/pip_package/ build_pip_package_with_cmake.sh does, in the form QNX's patch to that script gives it (TENSORFLOW_TARGET=nto: CMake is run before the script, which then only assembles the package from CMAKE_BUILD_DIR). The same TensorFlow release as the tensorflow-lite component (2.16.1, whose QNX patches exist); QNX's package list names 2.21.0, for which there are no QNX patches yet. The source, its QNX patches and the pinned dependencies (abseil, cpuinfo, ruy, farmhash, Eigen, ml_dtypes, with their QNX patches) are the tensorflow-lite recipe's: ports/tensorflow-lite is read for them, nothing is copied. Unlike the tensorflow-lite component, TFLite is linked statically into the module (BUILD_SHARED_LIBS=OFF, position independent), as upstream's wheel is: the module needs no libtensorflow-lite.so at run time, and so has no second copy of TFLite's XNNPACK, pthreadpool or farmhash libraries next to the components of those names. XNNPACK is on, as in the tensorflow-lite component (its assembly kernels off, as there). Headers come from the staging tree: Python's, pybind11's (the pybind11 component) and numpy's C API (numpy/_core/include); the module is linked with libpython like the other extension modules here. LIBRT=OFF: abseil links -lrt when find_library finds one; QNX has those functions in libc. The wheel is made by the patched script with the build machine's Python of the target's version (scripts/lib/pywheel.sh) and unpacked into site-packages.
- tensorflow-lite's QNX patches go on the TensorFlow tree first (qnxbuild only applies this port's own patches/), then its do_patch fetches and patches the pinned dependencies.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-tflite-runtime`.

### 5. What it installs

9 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-tflite-runtime` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-tflite-runtime
ls dists/8.0/*/ | grep '^python3-tflite-runtime-'
```

This writes `python3-tflite-runtime-<ver>-r0.tar.gz` (run time) and `python3-tflite-runtime-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-tflite-runtime
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-tflite-runtime-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-tflite-runtime-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_tflite_runtime`](../../tests/src/) links python3-tflite-runtime the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-tflite-runtime`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-tflite-runtime
/usr/local/bin/qnx-port-tests/test_python3_tflite_runtime
```

```
== python3-tflite-runtime ==
  ok   ...
PASS python3-tflite-runtime
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_tflite_runtime` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_tflite_runtime`](../../tests/src/) -- a program linked against python3-tflite-runtime the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - tflite_runtime.__version__ is a 2.x release
   - the test model: 432 bytes, identifier TFL3
   - one input: float32 [1,4]
   - one output: y, [1,4]
   - ADD(x, …) with x = … -> …
   - a second invoke with new input -> …
   - loaded from a file (model_path, 2 threads): ones -> …
   - a non-model is refused
   - a non-model is refused (ValueError)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-tflite-runtime 2.16.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/python3-tflite-runtime-2.16.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-tflite-runtime 2.16.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/python3-tflite-runtime-2.16.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.16.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-tflite-runtime=<version>`), sources in `ported/python3-tflite-runtime/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-tflite-runtime`; port one with `scripts/port-update python3-tflite-runtime`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
