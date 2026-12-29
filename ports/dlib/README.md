# dlib 20.1

> C++ toolkit of machine learning, optimization and image processing

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/davisking/dlib.git (tag `v20.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`openblas`](../openblas/) [`libpng`](../libpng/) [`zlib`](../zlib/) [`libjpeg-turbo`](../libjpeg-turbo/) [`giflib`](../giflib/) [`libwebp`](../libwebp/) [`sqlite`](../sqlite/) |
| Run-time dependencies | [`giflib`](../giflib/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libwebp`](../libwebp/) [`openblas`](../openblas/) [`sqlite`](../sqlite/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_dlib`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `dlib` (programs, shared libraries, run-time data) and `dlib-dev` (headers, pkg-config/CMake files, static libraries; needs `dlib`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`dlib`](https://openqnx.github.io/oss/package/x86_64/dlib.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dlib.html)) · [`dlib-dev`](https://openqnx.github.io/oss/package/x86_64/dlib-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dlib-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add dlib` (dependencies come along); one version: `apk add dlib=<version>` | `apk del dlib` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install dlib` (dependencies first) | `oss-get remove dlib` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`dlib-dev` the same way, by its own name (`apk add dlib-dev`, `oss-get install dlib-dev`, by hand with its own file and list `dlib-dev.list`); remove it before `dlib`, which it needs.

```sh
# on the QNX target, as root
apk add dlib dlib-dev
apk add qnx-test-dlib && /usr/local/bin/qnx-port-tests/test_dlib    # its on-target test, from tests-8.0.6-<arch>
apk del dlib dlib-dev qnx-test-dlib
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/dlib.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/dlib.list
rm var/lib/manual/dlib.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild dlib` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (7 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openblas libpng zlib libjpeg-turbo giflib libwebp sqlite
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v20.1 --recurse-submodules --shallow-submodules \
    https://github.com/davisking/dlib.git src/dlib
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/dlib -B build/$QNX_ARCH/dlib -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DDLIB_NO_GUI_SUPPORT=ON \
      -DDLIB_USE_CUDA=OFF \
      -DDLIB_USE_MKL_FFT=OFF \
      -DDLIB_USE_MKL_SEQUENTIAL=OFF \
      -DDLIB_USE_MKL_WITH_TBB=OFF \
      -DDLIB_USE_FFMPEG=OFF \
      -DDLIB_JXL_SUPPORT=OFF \
      -DDLIB_USE_BLAS=ON \
      -DDLIB_USE_LAPACK=ON \
      -DDLIB_PNG_SUPPORT=ON \
      -DDLIB_JPEG_SUPPORT=ON \
      -DDLIB_GIF_SUPPORT=ON \
      -DDLIB_WEBP_SUPPORT=ON \
      -DDLIB_LINK_WITH_SQLITE3=ON
cmake --build build/$QNX_ARCH/dlib -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/dlib
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- dlib: a C++ toolkit of machine-learning algorithms and the tools around them -- linear algebra (matrix, BLAS/LAPACK backed), optimization, SVMs and other classic learners, a deep-learning API (CPU), image processing with object and face detection, serialization, threading, networking. The shared library libdlib with the headers, pkg-config and CMake files. BSL-1.0.
- openblas: BLAS and LAPACK for the matrix code (it carries LAPACK). libpng, libjpeg-turbo, giflib, libwebp: load_image()/save_*() of those formats, from the staged libraries instead of dlib's bundled libpng/zlib and libjpeg sources. sqlite: dlib::database.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH dlib`.

### 5. What it installs

1121 files under `/usr/local`: 2 shared-library entries, 1114 headers.

```
/usr/local/lib/libdlib.so
/usr/local/lib/libdlib.so.20.1.0
```

The complete list is `stage/<arch>/.manifest/dlib` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa dlib
ls dists/8.0/*/ | grep '^dlib-'
```

This writes `dlib-<ver>-r0.tar.gz` (run time) and `dlib-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add dlib
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/dlib-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/dlib-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_dlib`](../../tests/src/) links dlib the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-dlib`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-dlib
/usr/local/bin/qnx-port-tests/test_dlib
```

```
== dlib ==
  ok   ...
PASS dlib
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_dlib` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_dlib`](../../tests/src/) -- a program linked against dlib the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - built with BLAS (DLIB_USE_BLAS)
   - built with LAPACK (DLIB_USE_LAPACK)
   - built with PNG, JPEG, WebP and GIF support
   - det([[4,1],[2,3]]) = 10
   - inv(A) * A is the identity
   - LU solve: x = (1.4, 3.4)
   - eigenvalues of [[2,1],[1,2]] are 1 and 3
   - a 200x200 product equals the plain loop
   - the FFT of an impulse is flat
   - BFGS finds the Rosenbrock minimum at (1, 1)
   - a linear SVM separates the two point clouds and classifies new points
   - k-means puts every point into the cluster of its cloud
   - PNG: written and read back exactly
   - load_image() recognizes the PNG file
   - PNG round trip
   - WebP (lossless): written and read back exactly
   - WebP round trip
   - JPEG (quality 95): read back close to the original
   - JPEG round trip
   - two blobs and the background are labelled
   - resize_image() to half the size
   - a map, a matrix and a string serialized and read back
   - compress_stream: 8000 bytes shrink below a tenth and come back
   - base64(hello) = aGVsbG8= and back
   - md5(abc)
   - ... and 12 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dlib 20.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/dlib-20.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dlib 20.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/dlib-20.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **20.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add dlib=<version>`), sources in `ported/dlib/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates dlib`; port one with `scripts/port-update dlib`.

<details><summary>recipe.sh</summary>

```bash
# dlib: a C++ toolkit of machine-learning algorithms and the tools around
# them -- linear algebra (matrix, BLAS/LAPACK backed), optimization, SVMs and
# other classic learners, a deep-learning API (CPU), image processing with
# object and face detection, serialization, threading, networking. The
# shared library libdlib with the headers, pkg-config and CMake files.
# BSL-1.0.
VERSION=20.1; GIT=https://github.com/davisking/dlib.git; REF=v20.1
# openblas: BLAS and LAPACK for the matrix code (it carries LAPACK).
# libpng, libjpeg-turbo, giflib, libwebp: load_image()/save_*() of those
# formats, from the staged libraries instead of dlib's bundled libpng/zlib
# and libjpeg sources. sqlite: dlib::database.
DEPS="openblas libpng zlib libjpeg-turbo giflib libwebp sqlite"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  # The GUI classes are written for X11, which QNX does not have.
  -DDLIB_NO_GUI_SUPPORT=ON
  # No CUDA or MKL on QNX; the FFmpeg video classes and JPEG XL are left out
  # (two large dependencies for one loader each).
  -DDLIB_USE_CUDA=OFF -DDLIB_USE_MKL_FFT=OFF -DDLIB_USE_MKL_SEQUENTIAL=OFF -DDLIB_USE_MKL_WITH_TBB=OFF
  -DDLIB_USE_FFMPEG=OFF -DDLIB_JXL_SUPPORT=OFF
  -DDLIB_USE_BLAS=ON -DDLIB_USE_LAPACK=ON
  -DDLIB_PNG_SUPPORT=ON -DDLIB_JPEG_SUPPORT=ON -DDLIB_GIF_SUPPORT=ON -DDLIB_WEBP_SUPPORT=ON
  -DDLIB_LINK_WITH_SQLITE3=ON
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
