# python3-opencv 4.14.0

> OpenCV Python bindings (the cv2 module) for the ported python3 and numpy

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/opencv/opencv.git (tag `4.14.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`opencv`](../opencv/) [`python3`](../python3/) [`numpy`](../numpy/) |
| Run-time dependencies | [`opencv`](../opencv/) [`python3`](../python3/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_opencv`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-opencv`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-opencv`](https://openqnx.github.io/oss/package/x86_64/python3-opencv.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-opencv.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-opencv` (dependencies come along); one version: `apk add python3-opencv=<version>` | `apk del python3-opencv` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-opencv` (dependencies first) | `oss-get remove python3-opencv` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-opencv && /usr/local/bin/qnx-port-tests/test_python3_opencv    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-opencv qnx-test-python3-opencv
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-opencv.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-opencv.list
rm var/lib/manual/python3-opencv.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-opencv` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild opencv python3 numpy
```

<details><summary>Full build chain (19)</summary>

[`bzip2`](../bzip2/) [`eigen`](../eigen/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`opencv`](../opencv/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 4.14.0 --recurse-submodules --shallow-submodules \
    https://github.com/opencv/opencv.git src/python3-opencv
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-opencv; B=build/$QNX_ARCH/python3-opencv; mkdir -p $B
```

```bash
do_configure() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" sp="lib/python$QNX_PYV/site-packages" ocv suffix py
  # The opencv component's version and CMake arguments, from its recipe.
  mapfile -t ocv < <( CMAKE_ARGS_EXTRA=(); source "$WS/ports/opencv/recipe.sh" >/dev/null 2>&1; printf '%s\n' "$VERSION" "${CMAKE_ARGS_EXTRA[@]}" )
  [ "${ocv[0]}" = "$VERSION" ] || { echo "ports/opencv builds ${ocv[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ -f "$STAGE$PREFIX/$sp/numpy/_core/include/numpy/ndarrayobject.h" ] || { echo "numpy's headers are not staged"; return 1; }
  # The extension suffix of the target's Python (".cpython-314.so"), from
  # the sysconfig data the python3 component stages: asking the build
  # machine's interpreter (what OpenCV does) would give Linux's.
  suffix=$("$hostpy" -c 'import sys, importlib.util as u
s = u.spec_from_file_location("d", sys.argv[1]); m = u.module_from_spec(s); s.loader.exec_module(m)
print(m.build_time_vars["EXT_SUFFIX"])' "$STAGE$PREFIX/lib/python$QNX_PYV/_sysconfigdata__qnx_.py") || return 1
  [ -n "$suffix" ] || return 1
  local py=(
    -DBUILD_opencv_python3=ON -DBUILD_opencv_python_bindings_generator=ON
    # OpenCV's detection stays off (see ports/opencv): it would find the
    # build machine's Python and numpy. Everything it would have found is
    # named here instead.
    -DOPENCV_PYTHON_SKIP_DETECTION=ON
    # runs the bindings generator (gen2.py) on the build machine; the two
    # versions also turn on the typing stubs (cv2.typing)
    -DPYTHON_DEFAULT_EXECUTABLE="$hostpy" -DPYTHON_DEFAULT_VERSION="$QNX_PYV"
    -DPYTHON3_EXECUTABLE="$hostpy" -DPYTHON3_VERSION_STRING="$QNX_PYV"
    -DPYTHON3_VERSION_MAJOR="${QNX_PYV%%.*}" -DPYTHON3_VERSION_MINOR="${QNX_PYV##*.}"
    -DPYTHON3_INCLUDE_PATH="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPYTHON3_NUMPY_INCLUDE_DIRS="$STAGE$PREFIX/$sp/numpy/_core/include"
    -DPYTHON3_CVPY_SUFFIX="$suffix"
    # linked against libpython, as the other extension modules here are
    -DOPENCV_FORCE_PYTHON_LIBS=ON -DPYTHON3_LIBRARIES="$STAGE$PREFIX/lib/libpython$QNX_PYV.so"
    # relative to the prefix: cv2/ with its loader, cv2/python-3.14/cv2*.so
    -DPYTHON3_PACKAGES_PATH="$sp" -DOPENCV_PYTHON3_INSTALL_PATH="$sp" )
  # The same command qnxbuild runs for a CMake component, with the opencv
  # component's arguments first: a later -D wins.
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
    "${ocv[@]:1}" "${py[@]}"
}
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)" --target opencv_python3; }
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" --component python
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/cv2/python-$QNX_PYV"/cv2*.so >/dev/null
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cv2, OpenCV's Python bindings, for the ported python3 and numpy -- as a component of its own, so that the opencv component (the C++ libraries) does not come to depend on python3, numpy and openblas. OpenCV builds cv2 only as part of its own tree (its "standalone" mode for modules/python still needs the build directory of a full OpenCV build with the bindings generator run). So this recipe configures the same source tree with the configuration of ports/opencv -- read from that recipe, not copied -- plus the Python options, builds the one target opencv_python3 (the libraries it links are compiled again in this build directory and stay there), and installs the "python" install component only: the cv2 package in site-packages. The cv2 extension then needs libopencv_*.so.414 by soname, which the opencv component provides. Same tree and patches as the opencv component (the VERSION/GIT/REF line above must be the one of ports/opencv/recipe.sh: qnxbuild takes a tree fetched for anything else for a stale one). Fetched here only when it is not there yet.
- cv2 imports numpy when it is loaded; libopencv_* and libpython are found from the extension's DT_NEEDED.
- Only the "python" component: the libraries, headers and CMake files of this build are the opencv component's files.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-opencv`.

### 5. What it installs

60 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-opencv` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-opencv
ls dists/8.0/*/ | grep '^python3-opencv-'
```

This writes `python3-opencv-<ver>-r0.tar.gz` (run time) and `python3-opencv-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-opencv
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-opencv-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-opencv-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_opencv`](../../tests/src/) links python3-opencv the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-opencv`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-opencv
/usr/local/bin/qnx-port-tests/test_python3_opencv
```

```
== python3-opencv ==
  ok   ...
PASS python3-opencv
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_opencv` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_opencv`](../../tests/src/) -- a program linked against python3-opencv the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 4.14.0 and constants
   - MatLike
   - rectangle (10,10)-(30,30) filled: 441 pixels set
   - its corners are where they were asked
   - line and filled circle drawn into a BGR array in place
   - putText draws glyphs
   - BGR2GRAY: blue 29, green 150, red 76, white 255 (0.114, 0.587, 0.299)
   - BGR2HSV: hue 120, 60, 0 (halved degrees); white has no saturation
   - BGR2RGB equals reversing the channel axis in numpy
   - split and merge
   - cv2.add saturates at 255 where numpy wraps to 44
   - subtract (saturating), absdiff, addWeighted
   - bitwise_and, bitwise_not
   - norm([3,4]) = 5, L1 = 7
   - invert [[4,7],[2,6]] = [[0.6,-0.7],[-0.2,0.4]]
   - solve [[3,1],[1,2]] x = [9,8] -> [2,3]
   - minMaxLoc (locations are x, y) and mean
   - threshold at 127: the 128 values above it become 255
   - Otsu's threshold separates a two-level image
   - findContours: one contour of 4 points, area 400, perimeter 80, bounding box (10,10,21,21)
   - moments: mass 441, centroid (20, 20)
   - connectedComponentsWithStats: background and two blobs of 200 and 441 pixels
   - dilate 23x23, erode 19x19, opening leaves the square
   - calcHist: 441 at 255, 9559 at 0
   - integral image
   - ... and 25 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opencv 4.12.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-opencv-4.12.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opencv 4.14.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-opencv-4.14.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opencv 4.14.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-opencv-4.14.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opencv 4.12.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/python3-opencv-4.12.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opencv 4.14.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-opencv-4.14.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opencv 4.14.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-opencv-4.14.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.14.0**. Kept from earlier: `4.12.0` ([recipe and patches](versions/4.12.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-opencv=<version>`), sources in `ported/python3-opencv/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-opencv`; port one with `scripts/port-update python3-opencv`.

<details><summary>recipe.sh</summary>

```bash
VERSION=4.14.0; GIT=https://github.com/opencv/opencv.git; REF=4.14.0
# cv2, OpenCV's Python bindings, for the ported python3 and numpy -- as a
# component of its own, so that the opencv component (the C++ libraries)
# does not come to depend on python3, numpy and openblas.
#
# OpenCV builds cv2 only as part of its own tree (its "standalone" mode for
# modules/python still needs the build directory of a full OpenCV build with
# the bindings generator run). So this recipe configures the same source
# tree with the configuration of ports/opencv -- read from that recipe, not
# copied -- plus the Python options, builds the one target opencv_python3
# (the libraries it links are compiled again in this build directory and
# stay there), and installs the "python" install component only: the cv2
# package in site-packages. The cv2 extension then needs libopencv_*.so.414
# by soname, which the opencv component provides.
#
# Same tree and patches as the opencv component (the VERSION/GIT/REF line
# above must be the one of ports/opencv/recipe.sh: qnxbuild takes a tree
# fetched for anything else for a stale one). Fetched here only when it is
# not there yet.
SRCROOT="$SRC_DIR/opencv"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  local p; for p in "$WS"/ports/opencv/patches/*.patch; do
    echo "-- patch (opencv) $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
DEPS="opencv python3 numpy"
# cv2 imports numpy when it is loaded; libopencv_* and libpython are found
# from the extension's DT_NEEDED.
RUNTIME_DEPS="python3 numpy"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV
do_configure() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" sp="lib/python$QNX_PYV/site-packages" ocv suffix py
  # The opencv component's version and CMake arguments, from its recipe.
  mapfile -t ocv < <( CMAKE_ARGS_EXTRA=(); source "$WS/ports/opencv/recipe.sh" >/dev/null 2>&1; printf '%s\n' "$VERSION" "${CMAKE_ARGS_EXTRA[@]}" )
  [ "${ocv[0]}" = "$VERSION" ] || { echo "ports/opencv builds ${ocv[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ -f "$STAGE$PREFIX/$sp/numpy/_core/include/numpy/ndarrayobject.h" ] || { echo "numpy's headers are not staged"; return 1; }
  # The extension suffix of the target's Python (".cpython-314.so"), from
  # the sysconfig data the python3 component stages: asking the build
  # machine's interpreter (what OpenCV does) would give Linux's.
  suffix=$("$hostpy" -c 'import sys, importlib.util as u
s = u.spec_from_file_location("d", sys.argv[1]); m = u.module_from_spec(s); s.loader.exec_module(m)
print(m.build_time_vars["EXT_SUFFIX"])' "$STAGE$PREFIX/lib/python$QNX_PYV/_sysconfigdata__qnx_.py") || return 1
  [ -n "$suffix" ] || return 1
  local py=(
    -DBUILD_opencv_python3=ON -DBUILD_opencv_python_bindings_generator=ON
    # OpenCV's detection stays off (see ports/opencv): it would find the
    # build machine's Python and numpy. Everything it would have found is
    # named here instead.
    -DOPENCV_PYTHON_SKIP_DETECTION=ON
    # runs the bindings generator (gen2.py) on the build machine; the two
    # versions also turn on the typing stubs (cv2.typing)
    -DPYTHON_DEFAULT_EXECUTABLE="$hostpy" -DPYTHON_DEFAULT_VERSION="$QNX_PYV"
    -DPYTHON3_EXECUTABLE="$hostpy" -DPYTHON3_VERSION_STRING="$QNX_PYV"
    -DPYTHON3_VERSION_MAJOR="${QNX_PYV%%.*}" -DPYTHON3_VERSION_MINOR="${QNX_PYV##*.}"
    -DPYTHON3_INCLUDE_PATH="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPYTHON3_NUMPY_INCLUDE_DIRS="$STAGE$PREFIX/$sp/numpy/_core/include"
    -DPYTHON3_CVPY_SUFFIX="$suffix"
    # linked against libpython, as the other extension modules here are
    -DOPENCV_FORCE_PYTHON_LIBS=ON -DPYTHON3_LIBRARIES="$STAGE$PREFIX/lib/libpython$QNX_PYV.so"
    # relative to the prefix: cv2/ with its loader, cv2/python-3.14/cv2*.so
    -DPYTHON3_PACKAGES_PATH="$sp" -DOPENCV_PYTHON3_INSTALL_PATH="$sp" )
  # The same command qnxbuild runs for a CMake component, with the opencv
  # component's arguments first: a later -D wins.
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
    "${ocv[@]:1}" "${py[@]}"
}
do_build() { cmake --build "$B" -j"$(nproc)" --target opencv_python3; }
# Only the "python" component: the libraries, headers and CMake files of
# this build are the opencv component's files.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" --component python
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/cv2/python-$QNX_PYV"/cv2*.so >/dev/null
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
