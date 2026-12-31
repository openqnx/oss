# zxing-cpp 3.2.3

> Barcode and QR code reading and writing library (C++20, C API)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/zxing-cpp/zxing-cpp.git (tag `v3.2.3`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_zxing_cpp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `zxing-cpp` (programs, shared libraries, run-time data) and `zxing-cpp-dev` (headers, pkg-config/CMake files, static libraries; needs `zxing-cpp`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`zxing-cpp`](https://openqnx.github.io/oss/package/x86_64/zxing-cpp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/zxing-cpp.html)) · [`zxing-cpp-dev`](https://openqnx.github.io/oss/package/x86_64/zxing-cpp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/zxing-cpp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add zxing-cpp` (dependencies come along); one version: `apk add zxing-cpp=<version>` | `apk del zxing-cpp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install zxing-cpp` (dependencies first) | `oss-get remove zxing-cpp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`zxing-cpp-dev` the same way, by its own name (`apk add zxing-cpp-dev`, `oss-get install zxing-cpp-dev`, by hand with its own file and list `zxing-cpp-dev.list`); remove it before `zxing-cpp`, which it needs.

```sh
# on the QNX target, as root
apk add zxing-cpp zxing-cpp-dev
apk add qnx-test-zxing-cpp && /usr/local/bin/qnx-port-tests/test_zxing_cpp    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del zxing-cpp zxing-cpp-dev qnx-test-zxing-cpp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/zxing-cpp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/zxing-cpp.list
rm var/lib/manual/zxing-cpp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild zxing-cpp` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v3.2.3 --recurse-submodules --shallow-submodules \
    https://github.com/zxing-cpp/zxing-cpp.git src/zxing-cpp
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/zxing-cpp < ports/zxing-cpp/patches/0001-gcc12-rmqr-coroutine.patch
```

**[`0001-gcc12-rmqr-coroutine.patch`](patches/0001-gcc12-rmqr-coroutine.patch)** — Move the rMQR grid sampling out of the coroutine (GCC 12 bug).

> GCC 12 (the SDP 8.0.6 compiler) rejects the C++20 coroutine SampleRMQR()
> with "error: array used as initializer" at its closing brace: the braced
> LocalGrid pattern lists (initializer_list arguments of find()) inside the
> coroutine body trip a GCC 12 coroutine bug (fixed in GCC 13). The part of
> the function after the format-information search -- alignment pattern
> search and grid sampling, the code with those lists -- moves unchanged into
> a plain function, SampleRMQRGrid(), which the coroutine co_yields. Same
> result; nothing else in the library needed changing (every core source
> file passes the QNX compiler).

Touches: `core/src/qrcode/QRDetector.cpp` · Upstream status: Inappropriate [workaround for a GCC 12 bug]

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/zxing-cpp -B build/$QNX_ARCH/zxing-cpp -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DZXING_READERS=ON \
      -DZXING_WRITERS=ON \
      -DZXING_USE_BUNDLED_ZINT=ON \
      -DZXING_C_API=ON \
      -DZXING_EXAMPLES=OFF \
      -DZXING_DEPENDENCIES=LOCAL \
      -DZXING_UNIT_TESTS=OFF \
      -DZXING_BLACKBOX_TESTS=OFF \
      -DZXING_PYTHON_MODULE=OFF
cmake --build build/$QNX_ARCH/zxing-cpp -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/zxing-cpp
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ZXing-C++: barcode reading and writing -- QR Code, Micro QR, rMQR, Aztec, DataMatrix, PDF417, MaxiCode (read), EAN/UPC, Code 39/93/128, Codabar, ITF, DataBar, DX film edge -- from camera frames or images (any pixel format through ImageView), and creation of codes (Image, SVG, text). C++20 library and its C API (ZXing/ZXingC.h).
- - writers: ON = the new zint-based writer (all formats), built from the copy of libzint in the source tree (ZXING_USE_BUNDLED_ZINT, no PNG): nothing is downloaded at configure time; - the example programs ZXingReader/ZXingWriter are off: they need stb_image, which CMake would clone from GitHub during the build (no stb component here); - no Python module, unit or black-box tests, documentation.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH zxing-cpp`.

### 5. What it installs

26 files under `/usr/local`: 3 shared-library entries, 18 headers.

```
/usr/local/lib/libZXing.so
/usr/local/lib/libZXing.so.3.2.3
/usr/local/lib/libZXing.so.4
```

The complete list is `stage/<arch>/.manifest/zxing-cpp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa zxing-cpp
ls dists/8.0/*/ | grep '^zxing-cpp-'
```

This writes `zxing-cpp-<ver>-r0.tar.gz` (run time) and `zxing-cpp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add zxing-cpp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/zxing-cpp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/zxing-cpp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_zxing_cpp`](../../tests/src/) links zxing-cpp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-zxing-cpp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-zxing-cpp
/usr/local/bin/qnx-port-tests/test_zxing_cpp
```

```
== zxing-cpp ==
  ok   ...
PASS zxing-cpp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_zxing_cpp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_zxing_cpp`](../../tests/src/) -- a program linked against zxing-cpp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - C API: ZXing_Version() 3.2.3
   - QR Code created (EC level H)
   - inverted (light on dark): read with tryInvert, isInverted
   - an image with no code: nothing found
   - SVG writer: an <svg> document
   - C API: create, write an image, read back the text

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zxing-cpp 3.2.2-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/zxing-cpp-3.2.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zxing-cpp 3.2.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/zxing-cpp-3.2.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zxing-cpp 3.2.2-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/zxing-cpp-3.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zxing-cpp 3.2.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/zxing-cpp-3.2.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.2.3**. Kept from earlier: `3.2.2` ([recipe and patches](versions/3.2.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add zxing-cpp=<version>`), sources in `ported/zxing-cpp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates zxing-cpp`; port one with `scripts/port-update zxing-cpp`.

<details><summary>recipe.sh</summary>

```bash
# ZXing-C++: barcode reading and writing -- QR Code, Micro QR, rMQR, Aztec,
# DataMatrix, PDF417, MaxiCode (read), EAN/UPC, Code 39/93/128, Codabar, ITF,
# DataBar, DX film edge -- from camera frames or images (any pixel format
# through ImageView), and creation of codes (Image, SVG, text). C++20 library
# and its C API (ZXing/ZXingC.h).
VERSION=3.2.3; GIT=https://github.com/zxing-cpp/zxing-cpp.git; REF=v3.2.3
DEPS=""
BUILDSYS=cmake
# - writers: ON = the new zint-based writer (all formats), built from the
#   copy of libzint in the source tree (ZXING_USE_BUNDLED_ZINT, no PNG):
#   nothing is downloaded at configure time;
# - the example programs ZXingReader/ZXingWriter are off: they need stb_image,
#   which CMake would clone from GitHub during the build (no stb component here);
# - no Python module, unit or black-box tests, documentation.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DZXING_READERS=ON -DZXING_WRITERS=ON -DZXING_USE_BUNDLED_ZINT=ON
                   -DZXING_C_API=ON -DZXING_EXAMPLES=OFF -DZXING_DEPENDENCIES=LOCAL
                   -DZXING_UNIT_TESTS=OFF -DZXING_BLACKBOX_TESTS=OFF -DZXING_PYTHON_MODULE=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
