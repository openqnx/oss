# opencv 4.14.0

> Open Source Computer Vision library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/opencv/opencv.git (tag `4.14.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`zlib`](../zlib/) [`eigen`](../eigen/) |
| Run-time dependencies | [`libavif`](../libavif/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_opencv`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `opencv` (programs, shared libraries, run-time data) and `opencv-dev` (headers, pkg-config/CMake files, static libraries; needs `opencv`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`opencv`](https://openqnx.github.io/oss/package/x86_64/opencv.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/opencv.html)) · [`opencv-dev`](https://openqnx.github.io/oss/package/x86_64/opencv-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/opencv-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add opencv` (dependencies come along); one version: `apk add opencv=<version>` | `apk del opencv` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install opencv` (dependencies first) | `oss-get remove opencv` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`opencv-dev` the same way, by its own name (`apk add opencv-dev`, `oss-get install opencv-dev`, by hand with its own file and list `opencv-dev.list`); remove it before `opencv`, which it needs.

```sh
# on the QNX target, as root
apk add opencv opencv-dev
apk add qnx-test-opencv && /usr/local/bin/qnx-port-tests/test_opencv    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del opencv opencv-dev qnx-test-opencv
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/opencv.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/opencv.list
rm var/lib/manual/opencv.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild opencv` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zlib eigen
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b 4.14.0 --recurse-submodules --shallow-submodules \
    https://github.com/opencv/opencv.git src/opencv
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/opencv < ports/opencv/patches/0001-dnn-bundled-flatbuffers-first.patch
```

**[`0001-dnn-bundled-flatbuffers-first.patch`](patches/0001-dnn-bundled-flatbuffers-first.patch)** — opencv dnn: find the bundled flatbuffers headers first.

> The TFLite importer's generated schema header asserts the exact version of
> the flatbuffers headers OpenCV bundles. With the flatbuffers port staged,
> its (newer) headers were found first and the build stopped on
> "Non-compatible flatbuffers version included": OpenCV adds the bundled
> directory as a system include directory, and the prefix's include directory
> is one too and comes first. The bundled directory is now a plain -I, which
> is searched before every system directory (naming it a second time with -I
> does nothing: the compiler ignores -I for a directory it has as -isystem).

Touches: `cmake/OpenCVDetectFlatbuffers.cmake` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/opencv -B build/$QNX_ARCH/opencv -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_TESTS=OFF \
      -DBUILD_PERF_TESTS=OFF \
      -DBUILD_EXAMPLES=OFF \
      -DBUILD_DOCS=OFF \
      -DBUILD_JAVA=OFF \
      -DBUILD_opencv_apps=OFF \
      -DBUILD_opencv_python2=OFF \
      -DBUILD_opencv_python3=OFF \
      -DOPENCV_PYTHON_SKIP_DETECTION=ON \
      -DBUILD_opencv_python_bindings_generator=OFF \
      -DWITH_V4L=OFF \
      -DWITH_GTK=OFF \
      -DWITH_QT=OFF \
      -DWITH_WIN32UI=OFF \
      -DWITH_FFMPEG=OFF \
      -DWITH_GSTREAMER=OFF \
      -DWITH_1394=OFF \
      -DWITH_OPENCL=OFF \
      -DWITH_CUDA=OFF \
      -DWITH_IPP=OFF \
      -DWITH_LAPACK=OFF \
      -DWITH_PROTOBUF=OFF \
      -DWITH_ITT=OFF \
      -DWITH_TBB=OFF \
      -DWITH_OPENEXR=OFF \
      -DWITH_JASPER=OFF \
      -DWITH_VA=OFF \
      -DWITH_VA_INTEL=OFF \
      -DWITH_WEBP=OFF \
      -DWITH_TIFF=OFF \
      -DWITH_OPENJPEG=OFF \
      -DBUILD_ZLIB=OFF \
      -DBUILD_PNG=ON \
      -DBUILD_JPEG=ON \
      -DWITH_EIGEN=ON \
      -DOPENCV_GENERATE_PKGCONFIG=ON \
      -DWITH_KLEIDICV=OFF \
      -DOPENCV_BIN_INSTALL_PATH=bin \
      -DOPENCV_LIB_INSTALL_PATH=lib \
      -DOPENCV_3P_LIB_INSTALL_PATH=lib/opencv4/3rdparty \
      -DOPENCV_CONFIG_INSTALL_PATH=lib/cmake/opencv4 \
      -DOPENCV_INCLUDE_INSTALL_PATH=include/opencv4 \
      -DOPENCV_OTHER_INSTALL_PATH=share/opencv4 \
      -DOPENCV_LICENSES_INSTALL_PATH=share/licenses/opencv4 \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/opencv -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/opencv
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH opencv`.

### 5. What it installs

439 files under `/usr/local`: 45 shared-library entries, 1 programs, 351 headers.

```
/usr/local/lib/libopencv_calib3d.so
/usr/local/lib/libopencv_calib3d.so.4.14.0
/usr/local/lib/libopencv_calib3d.so.414
/usr/local/lib/libopencv_core.so
/usr/local/lib/libopencv_core.so.4.14.0
/usr/local/lib/libopencv_core.so.414
/usr/local/lib/libopencv_dnn.so
/usr/local/lib/libopencv_dnn.so.4.14.0
/usr/local/lib/libopencv_dnn.so.414
/usr/local/lib/libopencv_features2d.so
/usr/local/lib/libopencv_features2d.so.4.14.0
/usr/local/lib/libopencv_features2d.so.414
/usr/local/lib/libopencv_flann.so
/usr/local/lib/libopencv_flann.so.4.14.0
/usr/local/lib/libopencv_flann.so.414
/usr/local/lib/libopencv_gapi.so
...
```

The complete list is `stage/<arch>/.manifest/opencv` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa opencv
ls dists/8.0/*/ | grep '^opencv-'
```

This writes `opencv-<ver>-r0.tar.gz` (run time) and `opencv-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add opencv
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/opencv-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/opencv-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_opencv`](../../tests/src/) links opencv the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-opencv`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-opencv
/usr/local/bin/qnx-port-tests/test_opencv
```

```
== opencv ==
  ok   ...
PASS opencv
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_opencv` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_opencv`](../../tests/src/) -- a program linked against opencv the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - Mat geometry
   - rectangle drawn
   - background untouched
   - GaussianBlur preserves size
   - Canny found edges
   - determinant

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | opencv 4.10.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/opencv-4.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.10.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/opencv-4.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.10.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/opencv-4.10.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.12.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/opencv-4.12.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.14.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/opencv-4.14.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.14.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/opencv-4.14.0-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | opencv 4.10.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/opencv-4.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.10.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/opencv-4.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.10.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/opencv-4.10.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.12.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/opencv-4.12.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.14.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/opencv-4.14.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | opencv 4.14.0-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/opencv-4.14.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.14.0**. Kept from earlier: `4.10.0` ([recipe and patches](versions/4.10.0/)), `4.12.0` ([recipe and patches](versions/4.12.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add opencv=<version>`), sources in `ported/opencv/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates opencv`; port one with `scripts/port-update opencv`.

<details><summary>recipe.sh</summary>

```bash
VERSION=4.14.0; GIT=https://github.com/opencv/opencv.git; REF=4.14.0
DEPS="zlib eigen"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF
                   -DBUILD_EXAMPLES=OFF -DBUILD_DOCS=OFF -DBUILD_JAVA=OFF
                   -DBUILD_opencv_apps=OFF -DBUILD_opencv_python2=OFF
                   -DBUILD_opencv_python3=OFF
                   # find_host_package(PythonInterp OFF) trips OpenCV's own macro under
                   # CMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY; no Python is wanted anyway
                   -DOPENCV_PYTHON_SKIP_DETECTION=ON
                   -DBUILD_opencv_python_bindings_generator=OFF
                   # QNX has no V4L/GTK/X11 desktop capture stack
                   -DWITH_V4L=OFF -DWITH_GTK=OFF -DWITH_QT=OFF -DWITH_WIN32UI=OFF
                   -DWITH_FFMPEG=OFF -DWITH_GSTREAMER=OFF -DWITH_1394=OFF
                   -DWITH_OPENCL=OFF -DWITH_CUDA=OFF -DWITH_IPP=OFF
                   -DWITH_LAPACK=OFF -DWITH_PROTOBUF=OFF -DWITH_ITT=OFF
                   -DWITH_TBB=OFF -DWITH_OPENEXR=OFF -DWITH_JASPER=OFF
                   # VA-API is auto-enabled on x86_64; QNX has no libva
                   -DWITH_VA=OFF -DWITH_VA_INTEL=OFF
                   -DWITH_WEBP=OFF -DWITH_TIFF=OFF -DWITH_OPENJPEG=OFF
                   -DBUILD_ZLIB=OFF -DBUILD_PNG=ON -DBUILD_JPEG=ON
                   -DWITH_EIGEN=ON -DOPENCV_GENERATE_PKGCONFIG=ON
                   # 4.14 turns the KleidiCV HAL on for every AArch64 (4.12: Android
                   # only); its NEON code needs -flax-vector-conversions, which
                   # OpenCV's HAL build does not pass, and stops on QNX's GCC 12 with
                   # "cannot convert 'uint8x16_t' to 'int8x16_t'". Off, as before.
                   -DWITH_KLEIDICV=OFF
                   # 4.12+ has an install layout for QNX, made for the SDP's own
                   # tree (<cpu>/usr/lib, usr/share/OpenCV): use the Unix one
                   -DOPENCV_BIN_INSTALL_PATH=bin -DOPENCV_LIB_INSTALL_PATH=lib
                   -DOPENCV_3P_LIB_INSTALL_PATH=lib/opencv4/3rdparty
                   -DOPENCV_CONFIG_INSTALL_PATH=lib/cmake/opencv4
                   -DOPENCV_INCLUDE_INSTALL_PATH=include/opencv4
                   -DOPENCV_OTHER_INSTALL_PATH=share/opencv4
                   -DOPENCV_LICENSES_INSTALL_PATH=share/licenses/opencv4
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
