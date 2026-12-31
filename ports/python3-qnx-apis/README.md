# python3-qnx-apis 0.0.1

> cv2-style camera capture (libcamapi) and window display (Screen, GLES) for Python on QNX

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/qnx/python3-qnx-apis.git |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`python3`](../python3/) [`numpy`](../numpy/) [`opencv`](../opencv/) [`python3-opencv`](../python3-opencv/) |
| Run-time dependencies | [`opencv`](../opencv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_qnx_apis`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-qnx-apis`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-qnx-apis`](https://openqnx.github.io/oss/package/x86_64/python3-qnx-apis.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-qnx-apis.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-qnx-apis` (dependencies come along); one version: `apk add python3-qnx-apis=<version>` | `apk del python3-qnx-apis` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-qnx-apis` (dependencies first) | `oss-get remove python3-qnx-apis` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-qnx-apis && /usr/local/bin/qnx-port-tests/test_python3_qnx_apis    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-qnx-apis qnx-test-python3-qnx-apis
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-qnx-apis.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-qnx-apis.list
rm var/lib/manual/python3-qnx-apis.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-qnx-apis` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (20 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 numpy opencv python3-opencv
```

<details><summary>Full build chain (20)</summary>

[`bzip2`](../bzip2/) [`eigen`](../eigen/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`opencv`](../opencv/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-opencv`](../python3-opencv/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/qnx/python3-qnx-apis.git src/python3-qnx-apis
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-qnx-apis < ports/python3-qnx-apis/patches/0001-setup-include-dirs-from-environment.patch
patch -p1 -d src/python3-qnx-apis < ports/python3-qnx-apis/patches/0002-qnx_apis-check-QNX-libraries-before-the-extension.patch
```

**[`0001-setup-include-dirs-from-environment.patch`](patches/0001-setup-include-dirs-from-environment.patch)** — setup.py: take the OpenCV and numpy include directories from the environment.

> setup.py names the two directories as absolute paths of the machine it runs
> on (/usr/include/opencv4 and /usr/lib/python3.14/site-packages/numpy/...),
> which is right only for a build on the QNX target itself. In a cross build
> they are the build machine's directories: missing, or another OpenCV and
> numpy than the target's. QNX_APIS_INCLUDE_DIRS (directories separated by
> ":") now replaces them; without it the upstream paths are used as before.

Touches: `setup.py` · Upstream status: QNX-specific (cross build)

**[`0002-qnx_apis-check-QNX-libraries-before-the-extension.patch`](patches/0002-qnx_apis-check-QNX-libraries-before-the-extension.patch)** — qnx_apis: check the QNX libraries before loading the extension.

> _qnx_apis_impl carries thread-local storage (pybind11's thread_local
> variables give it a PT_TLS segment). On QNX SDP 8.0.6 a dlopen() of a
> library with TLS whose dependency is missing does not return NULL: the
> runtime linker prints "ldd:FATAL: Could not clean up dynamic TLS memory"
> and exits the process. An image made by mkqnximage has no libcamapi, so
> "import qnx_apis" killed the interpreter there. libcamapi, libscreen,
> libEGL and libGLESv2 have no TLS; loading them through ctypes first turns
> a missing one into an ImportError that names it.

Touches: `qnx_apis/__init__.py` · Upstream status: QNX-specific (works around a QNX 8.0.6 loader defect)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-qnx-apis; B=build/$QNX_ARCH/python3-qnx-apis; mkdir -p $B
```

```bash
do_configure() {
  local src2="$SRC_DIR/opencv/modules/python/src2"
  [ -f "$src2/cv2_convert.cpp" ] || { echo "the opencv source tree is not there ($src2): scripts/qnxbuild -a $QNX_ARCH -f python3-opencv"; return 1; }
  rm -rf "$S/third_party/opencv/modules/python/src2" && mkdir -p "$S/third_party/opencv/modules/python" \
    && cp -R "$src2" "$S/third_party/opencv/modules/python/" || return 1
  # pybind11's setup helpers (Pybind11Extension) and headers, in the version
  # of the pybind11 component.
  qnx_py_venv "setuptools>=77" "pybind11==3.1.0"
}
```

```bash
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  local py="$STAGE$PREFIX/include/python$QNX_PYV"
  # patches/0001: OpenCV's and numpy's headers of the staging tree
  QNX_APIS_INCLUDE_DIRS="$STAGE$PREFIX/include/opencv4:$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" \
  CFLAGS="-O2 -D_QNX_SOURCE -I$py" CXXFLAGS="-O2 -D_QNX_SOURCE -I$py" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qnx_apis: QNX's own replacements for the parts of cv2 that OpenCV has no QNX backend for -- VideoCapture on the Sensor Framework's camera API (libcamapi) and namedWindow/imshow/waitKey on Screen with EGL/GLES 3 -- with the signatures of the cv2 functions, so that a script written for cv2.VideoCapture and cv2.imshow runs after "import qnx_apis" in their place. A pybind11 extension (_qnx_apis_impl) and a small Python package. Upstream has no release and no tag: the version is pyproject.toml's, the source is pinned to a commit. libcamapi, libscreen, libEGL and libGLESv2 are QNX's (the SDP's) libraries, linked from the SDP and not packaged; the target needs them, and a running Screen and sensor service to show or capture anything. Without a camera VideoCapture.isOpened() is False. The extension compiles two files of OpenCV's own Python bindings (cv2_convert.cpp, cv2_numpy.cpp: numpy array <-> cv::Mat). Upstream takes them from a git submodule, qnx-ports' OpenCV fork at 4.12.0 -- a full OpenCV checkout for two files. They are taken from the source tree the opencv and python3-opencv components are built from instead (the same version, and the cv::Mat they convert is that build's), so the submodule is not fetched.
- qnx_apis imports cv2 and numpy; libopencv_core/imgproc are found from the extension's DT_NEEDED.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-qnx-apis`.

### 5. What it installs

9 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-qnx-apis` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-qnx-apis
ls dists/8.0/*/ | grep '^python3-qnx-apis-'
```

This writes `python3-qnx-apis-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-qnx-apis
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-qnx-apis-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-qnx-apis-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_qnx_apis`](../../tests/src/) links python3-qnx-apis the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-qnx-apis`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-qnx-apis
/usr/local/bin/qnx-port-tests/test_python3_qnx_apis
```

```
== python3-qnx-apis ==
  ok   ...
PASS python3-qnx-apis
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_qnx_apis` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_qnx_apis`](../../tests/src/) -- a program linked against python3-qnx-apis the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - qnx_apis exports VideoCapture and the six window functions
   - the extension _qnx_apis_impl exports its 3 classes and 9 functions
   - CameraInfoImpl fields hold what is stored (C++ struct through pybind11)
   - a string for an integer field raises TypeError
   - a released (or never opened) capture: isOpened() and grab() are False
   - read() on a closed capture returns (False, empty array)
   - retrieve() too
   - default properties: 30 frames/s, 480 x 640
   - set() of frame rate, width and height before opening
   - get() returns the new values as floats
   - a property it does not have: set() False, get() -1
   - getBackendName() is libcamapi; exceptions off by default
   - in exception mode … on a closed capture raises cv2.error
   - waitAny() raises cv2.error (not supported)
   - release() of a closed capture, twice, is harmless
   - a camera is present: two frames read as BGR uint8 arrays (…)
   - the camera process: exit …, …
   - Screen is running: an image shown in a window, keys polled (…), window destroyed

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-qnx-apis 0.0.1-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-qnx-apis-0.0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-qnx-apis 0.0.1-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-qnx-apis-0.0.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-qnx-apis 0.0.1-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-qnx-apis-0.0.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-qnx-apis 0.0.1-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/python3-qnx-apis-0.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-qnx-apis 0.0.1-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-qnx-apis-0.0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-qnx-apis 0.0.1-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-qnx-apis-0.0.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.0.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-qnx-apis=<version>`), sources in `ported/python3-qnx-apis/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-qnx-apis`; port one with `scripts/port-update python3-qnx-apis`.

<details><summary>recipe.sh</summary>

```bash
VERSION=0.0.1; GIT=https://github.com/qnx/python3-qnx-apis.git; COMMIT=dfc95c4e5d6ec1e6e2ff8c168a3b0906778b7b79
# qnx_apis: QNX's own replacements for the parts of cv2 that OpenCV has no
# QNX backend for -- VideoCapture on the Sensor Framework's camera API
# (libcamapi) and namedWindow/imshow/waitKey on Screen with EGL/GLES 3 --
# with the signatures of the cv2 functions, so that a script written for
# cv2.VideoCapture and cv2.imshow runs after "import qnx_apis" in their
# place. A pybind11 extension (_qnx_apis_impl) and a small Python package.
#
# Upstream has no release and no tag: the version is pyproject.toml's, the
# source is pinned to a commit.
#
# libcamapi, libscreen, libEGL and libGLESv2 are QNX's (the SDP's) libraries,
# linked from the SDP and not packaged; the target needs them, and a running
# Screen and sensor service to show or capture anything. Without a camera
# VideoCapture.isOpened() is False.
#
# The extension compiles two files of OpenCV's own Python bindings
# (cv2_convert.cpp, cv2_numpy.cpp: numpy array <-> cv::Mat). Upstream takes
# them from a git submodule, qnx-ports' OpenCV fork at 4.12.0 -- a full
# OpenCV checkout for two files. They are taken from the source tree the
# opencv and python3-opencv components are built from instead (the same
# version, and the cv::Mat they convert is that build's), so the submodule
# is not fetched.
do_fetch() {
  git init -q "$SRCROOT" && git -C "$SRCROOT" remote add origin "$GIT" \
    && git -C "$SRCROOT" fetch -q --depth 1 origin "$COMMIT" \
    && git -C "$SRCROOT" -c advice.detachedHead=false checkout -q FETCH_HEAD
}
DEPS="python3 numpy opencv python3-opencv"
# qnx_apis imports cv2 and numpy; libopencv_core/imgproc are found from the
# extension's DT_NEEDED.
RUNTIME_DEPS="python3 numpy python3-opencv"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_configure() {
  local src2="$SRC_DIR/opencv/modules/python/src2"
  [ -f "$src2/cv2_convert.cpp" ] || { echo "the opencv source tree is not there ($src2): scripts/qnxbuild -a $QNX_ARCH -f python3-opencv"; return 1; }
  rm -rf "$S/third_party/opencv/modules/python/src2" && mkdir -p "$S/third_party/opencv/modules/python" \
    && cp -R "$src2" "$S/third_party/opencv/modules/python/" || return 1
  # pybind11's setup helpers (Pybind11Extension) and headers, in the version
  # of the pybind11 component.
  qnx_py_venv "setuptools>=77" "pybind11==3.1.0"
}
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  local py="$STAGE$PREFIX/include/python$QNX_PYV"
  # patches/0001: OpenCV's and numpy's headers of the staging tree
  QNX_APIS_INCLUDE_DIRS="$STAGE$PREFIX/include/opencv4:$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/numpy/_core/include" \
  CFLAGS="-O2 -D_QNX_SOURCE -I$py" CXXFLAGS="-O2 -D_QNX_SOURCE -I$py" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
