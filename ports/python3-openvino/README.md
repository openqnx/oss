# python3-openvino 2026.5.1

> OpenVINO Python bindings (the openvino package) for the ported python3 and numpy

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/openvinotoolkit/openvino.git (tag `2026.5.1`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`openvino`](../openvino/) [`python3`](../python3/) [`numpy`](../numpy/) [`pybind11`](../pybind11/) |
| Run-time dependencies | [`onetbb`](../onetbb/) [`openvino`](../openvino/) [`pugixml`](../pugixml/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_openvino`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-openvino`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-openvino`](https://openqnx.github.io/oss/package/x86_64/python3-openvino.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-openvino.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-openvino` (dependencies come along); one version: `apk add python3-openvino=<version>` | `apk del python3-openvino` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-openvino` (dependencies first) | `oss-get remove python3-openvino` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-openvino && /usr/local/bin/qnx-port-tests/test_python3_openvino    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-openvino qnx-test-python3-openvino
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-openvino.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-openvino.list
rm var/lib/manual/python3-openvino.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-openvino` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (30 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openvino python3 numpy pybind11
```

<details><summary>Full build chain (30)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`computelibrary`](../computelibrary/) [`expat`](../expat/) [`flatbuffers`](../flatbuffers/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`gflags`](../gflags/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`nlohmann_json`](../nlohmann_json/) [`numpy`](../numpy/) [`onetbb`](../onetbb/) [`onnx`](../onnx/) [`openblas`](../openblas/) [`opencl-headers`](../opencl-headers/) [`openssl`](../openssl/) [`openvino`](../openvino/) [`protobuf`](../protobuf/) [`pugixml`](../pugixml/) [`pybind11`](../pybind11/) [`python3`](../python3/) [`readline`](../readline/) [`snappy`](../snappy/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 2026.5.1 --recurse-submodules --shallow-submodules \
    https://github.com/openvinotoolkit/openvino.git src/python3-openvino
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-openvino; B=build/$QNX_ARCH/python3-openvino; mkdir -p $B
```

```bash
do_configure() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" ov
  mapfile -t ov < <( source "$WS/ports/openvino/recipe.sh" >/dev/null 2>&1
                     printf '%s\n' "$VERSION"; _ov_args && printf '%s\n' "${OV_ARGS[@]}" )
  [ "${ov[0]}" = "$VERSION" ] || { echo "ports/openvino builds ${ov[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ "${#ov[@]}" -gt 10 ] || { echo "no CMake arguments from ports/openvino"; return 1; }
  local py=(
    -DENABLE_PYTHON=ON -DENABLE_WHEEL=OFF
    # The build machine's Python 3.14 (hosttools) runs at build time and
    # decides the install directory (lib/python3.14/site-packages); the
    # headers, library and extension suffix are the target's (the build
    # machine's suffix would be cpython-314-x86_64-linux-gnu).
    -DPython3_EXECUTABLE="$hostpy"
    -DPython3_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPython3_LIBRARY="$STAGE$PREFIX/lib/libpython$QNX_PYV.so"
    -DPython3_SOABI=cpython-${QNX_PYV/./}
    -DPYTHON_MODULE_EXTENSION=.cpython-${QNX_PYV/./}.so )
  # openvino's arguments first: a later -D wins.
  cmake -S "$S" -B "$B" -G Ninja "${ov[@]:1}" "${py[@]}"
}
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)" --target pyopenvino py_ov_frontends openvino_jax_frontend; }
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" --component "pyopenvino_python$QNX_PYV" || return 1
  DESTDIR="$STAGE" cmake --install "$B" --component jax || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/openvino"/_pyopenvino*.so >/dev/null
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- The openvino Python package (import openvino: Core, Model, the op sets, the readers' Python modules) for the ported python3 and numpy -- as a component of its own, so that the openvino component (the C++ runtime, CPU plugin and readers) does not come to depend on python3 and numpy. OpenVINO builds its Python modules inside its own tree (alone, they need the build directory of a full OpenVINO build, its "developer package"). So this recipe configures the openvino component's tree with that component's CMake arguments -- taken from its recipe (_ov_args), not copied -- plus the Python options, builds only the Python modules (the libraries they link are compiled again in this build directory and stay there; the CPU plugin is not built) and installs only the Python package. _pyopenvino and the py_*_frontend modules then need libopenvino.so.2651 and the readers by soname, which the openvino component provides. Same tree and patches as the openvino component (the VERSION/GIT/REF line above must be that of ports/openvino/recipe.sh). Fetched here only when it is not there yet.
- openvino's Python package imports numpy when it is loaded; libopenvino and libpython are found from the modules' DT_NEEDED.
- Only the Python package's install component: everything else this build could install is the openvino component's. Plus the JAX reader (libopenvino_jax_frontend.so.2651), which OpenVINO installs only for Python (its "jax" component; the openvino component does not have it) and openvino.frontend.jax loads.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-openvino`.

### 5. What it installs

230 files under `/usr/local`: 2 shared-library entries.

```
/usr/local/lib/libopenvino_jax_frontend.so.2026.5.1
/usr/local/lib/libopenvino_jax_frontend.so.2651
```

The complete list is `stage/<arch>/.manifest/python3-openvino` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-openvino
ls dists/8.0/*/ | grep '^python3-openvino-'
```

This writes `python3-openvino-<ver>-r0.tar.gz` (run time) and `python3-openvino-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-openvino
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-openvino-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-openvino-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_openvino`](../../tests/src/) links python3-openvino the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-openvino`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-openvino
/usr/local/bin/qnx-port-tests/test_python3_openvino
```

```
== python3-openvino ==
  ok   ...
PASS python3-openvino
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_openvino` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_openvino`](../../tests/src/) -- a program linked against python3-openvino the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 2026.5
   - CPU is an available device (…)
   - OPTIMIZATION_CAPABILITIES
   - compiled with f32 inference precision
   - MatMul + Add + Relu gives [[0,5.5],[5,11.5]]
   - infer request with a named input
   - 3x3 convolution sums the windows: 45 54 81 90
   - softmax(1,2,3) = …
   - i32 Add is exact
   - dynamic batch dimension (1 and 4 rows)
   - AsyncInferQueue: eight requests on two streams, each with its own answer
   - save_model writes .xml and a .bin of the 8 weights
   - CPU
   - ONNX MatMul 17x33x9 matches numpy
   - a broken IR file raises an exception

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-openvino 2026.1.2-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/aarch64le/python3-openvino-2026.1.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-openvino 2026.5.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-openvino-2026.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-openvino 2026.1.2-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-openvino-2026.1.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-openvino 2026.5.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-openvino-2026.5.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.5.1**. Kept from earlier: `2026.1.2` ([recipe and patches](versions/2026.1.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-openvino=<version>`), sources in `ported/python3-openvino/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-openvino`; port one with `scripts/port-update python3-openvino`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2026.5.1; GIT=https://github.com/openvinotoolkit/openvino.git; REF=2026.5.1
# The openvino Python package (import openvino: Core, Model, the op sets,
# the readers' Python modules) for the ported python3 and numpy -- as a
# component of its own, so that the openvino component (the C++ runtime,
# CPU plugin and readers) does not come to depend on python3 and numpy.
#
# OpenVINO builds its Python modules inside its own tree (alone, they need
# the build directory of a full OpenVINO build, its "developer package").
# So this recipe configures the openvino component's tree with that
# component's CMake arguments -- taken from its recipe (_ov_args), not
# copied -- plus the Python options, builds only the Python modules (the
# libraries they link are compiled again in this build directory and stay
# there; the CPU plugin is not built) and installs only the Python package.
# _pyopenvino and the py_*_frontend modules then need libopenvino.so.2651
# and the readers by soname, which the openvino component provides.
#
# Same tree and patches as the openvino component (the VERSION/GIT/REF line
# above must be that of ports/openvino/recipe.sh). Fetched here only when it
# is not there yet.
SRCROOT="$SRC_DIR/openvino"
do_fetch() {
  git clone -q --recurse-submodules --shallow-submodules --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  local p; for p in "$WS"/ports/openvino/patches/*.patch; do
    echo "-- patch (openvino) $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
DEPS="openvino python3 numpy pybind11"
# openvino's Python package imports numpy when it is loaded; libopenvino and
# libpython are found from the modules' DT_NEEDED.
RUNTIME_DEPS="python3 numpy"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV
do_configure() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" ov
  mapfile -t ov < <( source "$WS/ports/openvino/recipe.sh" >/dev/null 2>&1
                     printf '%s\n' "$VERSION"; _ov_args && printf '%s\n' "${OV_ARGS[@]}" )
  [ "${ov[0]}" = "$VERSION" ] || { echo "ports/openvino builds ${ov[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ "${#ov[@]}" -gt 10 ] || { echo "no CMake arguments from ports/openvino"; return 1; }
  local py=(
    -DENABLE_PYTHON=ON -DENABLE_WHEEL=OFF
    # The build machine's Python 3.14 (hosttools) runs at build time and
    # decides the install directory (lib/python3.14/site-packages); the
    # headers, library and extension suffix are the target's (the build
    # machine's suffix would be cpython-314-x86_64-linux-gnu).
    -DPython3_EXECUTABLE="$hostpy"
    -DPython3_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPython3_LIBRARY="$STAGE$PREFIX/lib/libpython$QNX_PYV.so"
    -DPython3_SOABI=cpython-${QNX_PYV/./}
    -DPYTHON_MODULE_EXTENSION=.cpython-${QNX_PYV/./}.so )
  # openvino's arguments first: a later -D wins.
  cmake -S "$S" -B "$B" -G Ninja "${ov[@]:1}" "${py[@]}"
}
do_build() { cmake --build "$B" -j"$(nproc)" --target pyopenvino py_ov_frontends openvino_jax_frontend; }
# Only the Python package's install component: everything else this build
# could install is the openvino component's.
# Plus the JAX reader (libopenvino_jax_frontend.so.2651), which OpenVINO
# installs only for Python (its "jax" component; the openvino component does
# not have it) and openvino.frontend.jax loads.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" --component "pyopenvino_python$QNX_PYV" || return 1
  DESTDIR="$STAGE" cmake --install "$B" --component jax || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/openvino"/_pyopenvino*.so >/dev/null
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
