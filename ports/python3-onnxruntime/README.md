# python3-onnxruntime 1.32.0

> Python module of ONNX Runtime

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/microsoft/onnxruntime.git (tag `v1.32.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`numpy`](../numpy/) [`zlib`](../zlib/) [`libiconv`](../libiconv/) [`python3-packaging`](../python3-packaging/) [`python3-protobuf`](../python3-protobuf/) |
| Run-time dependencies | [`libiconv`](../libiconv/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_onnxruntime`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-onnxruntime`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-onnxruntime`](https://openqnx.github.io/oss/package/x86_64/python3-onnxruntime.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-onnxruntime.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-onnxruntime` (dependencies come along); one version: `apk add python3-onnxruntime=<version>` | `apk del python3-onnxruntime` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-onnxruntime` (dependencies first) | `oss-get remove python3-onnxruntime` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-onnxruntime && /usr/local/bin/qnx-port-tests/test_python3_onnxruntime    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-onnxruntime qnx-test-python3-onnxruntime
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-onnxruntime.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-onnxruntime.list
rm var/lib/manual/python3-onnxruntime.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-onnxruntime` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (19 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 numpy zlib libiconv python3-packaging python3-protobuf
```

<details><summary>Full build chain (19)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-packaging`](../python3-packaging/) [`python3-protobuf`](../python3-protobuf/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.32.0 --recurse-submodules --shallow-submodules \
    https://github.com/microsoft/onnxruntime.git src/python3-onnxruntime
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-onnxruntime; B=build/$QNX_ARCH/python3-onnxruntime; mkdir -p $B
```

```bash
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
```

```bash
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
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- onnxruntime (Python): the Python API of ONNX Runtime -- InferenceSession (load an ONNX model, run it on numpy arrays), SessionOptions, the graph optimization and quantization tools of the onnxruntime package. The version of ports/onnxruntime, as a component of its own: upstream's Python module (onnxruntime_pybind11_state) is not a wrapper of libonnxruntime.so, it links ONNX Runtime's static libraries itself, so the sources are compiled once more here with onnxruntime_ENABLE_PYTHON=ON and the C/C++ component keeps having no Python dependency. The two are updated together (same sources, same QNX patches, same pinned dependencies).
- numpy: the module is compiled against numpy's C API headers and imports numpy. zlib, libiconv: linked by the module. python3-packaging, python3-protobuf: named by the wheel's requirements (the model tools).
- The protoc of the build machine, in the version ONNX Runtime pins (cmake/deps.txt) -- see ports/onnxruntime/recipe.sh, which builds the same one in the same place.
- The source tree is this component's own (the build writes the Python package next to it), with the QNX patches of ports/onnxruntime.
- The module target also assembles the Python package (onnxruntime/ with capi/onnxruntime_pybind11_state.so) in the build directory; the wheel is made there (upstream runs setup.py from that directory too) with the target's sysconfig data, as qnx_py_wheel does for the other extension modules.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-onnxruntime`.

### 5. What it installs

321 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-onnxruntime` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-onnxruntime
ls dists/8.0/*/ | grep '^python3-onnxruntime-'
```

This writes `python3-onnxruntime-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-onnxruntime
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-onnxruntime-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-onnxruntime-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_onnxruntime`](../../tests/src/) links python3-onnxruntime the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-onnxruntime`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-onnxruntime
/usr/local/bin/qnx-port-tests/test_python3_onnxruntime
```

```
== python3-onnxruntime ==
  ok   ...
PASS python3-onnxruntime
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_onnxruntime` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_onnxruntime`](../../tests/src/) -- a program linked against python3-onnxruntime the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - onnxruntime 1.32.0
   - the CPU execution provider is available
   - get_device() is CPU
   - the session runs on the CPU provider
   - [[1,2],[3,4]] x [[5,6],[7,8]] = [[19,22],[43,50]]
   - run() with a list of output names
   - … products of … sizes equal numpy's, … thread(s)
   - OrtValue from numpy: tensor(float) [2, 3] on cpu
   - OrtValue back to numpy
   - run_with_ort_values
   - a session from a file; the optimized model is written
   - the model and its optimized copy give the same product
   - model metadata: graph name mm

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-onnxruntime 1.32.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-onnxruntime-1.32.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-onnxruntime 1.32.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-onnxruntime-1.32.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.32.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-onnxruntime=<version>`), sources in `ported/python3-onnxruntime/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-onnxruntime`; port one with `scripts/port-update python3-onnxruntime`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
