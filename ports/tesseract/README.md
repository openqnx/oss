# tesseract 5.5.6

> Tesseract OCR engine (libtesseract and the tesseract program)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/tesseract-ocr/tesseract.git (tag `5.5.6`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`leptonica`](../leptonica/) [`libarchive`](../libarchive/) [`libtiff`](../libtiff/) |
| Run-time dependencies | [`leptonica`](../leptonica/) [`libarchive`](../libarchive/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tesseract`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `tesseract` (programs, shared libraries, run-time data) and `tesseract-dev` (headers, pkg-config/CMake files, static libraries; needs `tesseract`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tesseract`](https://openqnx.github.io/oss/package/x86_64/tesseract.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tesseract.html)) · [`tesseract-dev`](https://openqnx.github.io/oss/package/x86_64/tesseract-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tesseract-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tesseract` (dependencies come along); one version: `apk add tesseract=<version>` | `apk del tesseract` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tesseract` (dependencies first) | `oss-get remove tesseract` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`tesseract-dev` the same way, by its own name (`apk add tesseract-dev`, `oss-get install tesseract-dev`, by hand with its own file and list `tesseract-dev.list`); remove it before `tesseract`, which it needs.

```sh
# on the QNX target, as root
apk add tesseract tesseract-dev
apk add qnx-test-tesseract && /usr/local/bin/qnx-port-tests/test_tesseract    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del tesseract tesseract-dev qnx-test-tesseract
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tesseract.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tesseract.list
rm var/lib/manual/tesseract.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tesseract` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (26 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild leptonica libarchive libtiff
```

<details><summary>Full build chain (26)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`lcms2`](../lcms2/) [`leptonica`](../leptonica/) [`libarchive`](../libarchive/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libxml2`](../libxml2/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openjpeg`](../openjpeg/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 5.5.6 --recurse-submodules --shallow-submodules \
    https://github.com/tesseract-ocr/tesseract.git src/tesseract
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/tesseract < ports/tesseract/patches/0001-gcc12-neon-dotprod-target.patch
```

**[`0001-gcc12-neon-dotprod-target.patch`](patches/0001-gcc12-neon-dotprod-target.patch)** — Name armv8.2-a in the dotprod target attribute for GCC 10-12.

> The NEON dot-product kernel (src/arch/intsimdmatrixneon.cpp) marks its
> function __attribute__((target("+dotprod"))) for GCC >= 10. GCC 12 (the
> SDP 8.0.6 aarch64 compiler) still refuses to inline arm_neon.h's vdotq_s32,
> which it declares for "arch=armv8.2-a+dotprod", into that function ("inlining
> failed in call to always_inline vdotq_s32: target specific option
> mismatch"), and the aarch64le build stops. For GCC 10-12 the attribute names
> the architecture level as well; GCC 13+ keeps upstream's form. The kernel
> is still chosen at run time only on CPUs with the instruction (SIMDDetect).

Touches: `src/arch/intsimdmatrixneon.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/tesseract -B build/$QNX_ARCH/tesseract -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_TRAINING_TOOLS=OFF \
      -DGRAPHICS_DISABLED=ON \
      -DDISABLE_CURL=ON \
      -DDISABLE_ARCHIVE=OFF \
      -DDISABLE_TIFF=OFF \
      -DOPENMP_BUILD=OFF \
      -DENABLE_NATIVE=OFF \
      -DENABLE_PRECOMPILED_HEADERS=OFF \
      -DENABLE_CCACHE=OFF \
      -DINSTALL_CONFIGS=ON \
      -DBUILD_TESTS=OFF \
      -DTESSDATA_PREFIX="$PREFIX/share" \
      -DLEPT_TIFF_RESULT=0 \
      -DLEPT_TIFF_RESULT__TRYRUN_OUTPUT=
cmake --build build/$QNX_ARCH/tesseract -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/tesseract
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Tesseract: optical character recognition -- the LSTM engine and the legacy engine, 100+ languages through trained data files, output as text, hOCR, ALTO, TSV, searchable PDF; libtesseract (C++ and C API) and the tesseract program. The English model is the separate tesseract-data-eng component: models are data, chosen per language, and the program needs at least one.
- - libarchive: models packed in archives; libtiff: multi-page TIFF input; curl off (reading images from URLs: not something an OCR on a device should do on its own); - no training tools (they need ICU, Pango and Cairo and are for making models, not using them); no ScrollView debugging viewer (a Java GUI); - SIMD: what the compiler supports, chosen at run time (AVX/AVX2/FMA/SSE4.1 on x86_64, NEON on aarch64); no -march=native (ENABLE_NATIVE OFF); - OpenMP off (upstream default: slower in practice, issue #1662); - no precompiled headers or ccache (every build starts clean); - LEPT_TIFF_RESULT=0: CMake asks whether Leptonica can write TIFF by running a test program, which a cross build cannot; ports/leptonica is built with TIFF (STRICT_CONF), so the answer is "yes" (exit status 0). TESSDATA_PREFIX: without it the compiled-in model directory is "./"; $PREFIX/share makes it $PREFIX/share/tessdata/, where the configs are installed and tesseract-data-eng puts eng.traineddata (the environment variable TESSDATA_PREFIX and --tessdata-dir still override it).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tesseract`.

### 5. What it installs

54 files under `/usr/local`: 3 shared-library entries, 1 programs, 12 headers.

```
/usr/local/lib/libtesseract.so
/usr/local/lib/libtesseract.so.5.5
/usr/local/lib/libtesseract.so.5.5.6
/usr/local/bin/tesseract
```

The complete list is `stage/<arch>/.manifest/tesseract` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tesseract
ls dists/8.0/*/ | grep '^tesseract-'
```

This writes `tesseract-<ver>-r0.tar.gz` (run time) and `tesseract-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tesseract
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tesseract-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tesseract-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tesseract`](../../tests/src/) links tesseract the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tesseract`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tesseract
/usr/local/bin/qnx-port-tests/test_tesseract
```

```
== tesseract ==
  ok   ...
PASS tesseract
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tesseract` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tesseract`](../../tests/src/) -- a program linked against tesseract the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - TessVersion 5.5.6
   - page drawn (two text lines, white border)
   - a blank page: no text
   - tesseract --version: tesseract 5.5.6, leptonica-1.87.0
   - tesseract --list-langs: eng
   - tesseract page.png stdout: \"quick brown fox\"
   - tesseract page.png out pdf: a PDF file

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tesseract 5.5.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/tesseract-5.5.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tesseract-data-eng 4.1.0-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/tesseract-data-eng-4.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tesseract 5.5.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/tesseract-5.5.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tesseract 5.5.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/tesseract-5.5.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tesseract-data-eng 4.1.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/tesseract-data-eng-4.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tesseract 5.5.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/tesseract-5.5.6-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.5.6**. Kept from earlier: `5.5.5` ([recipe and patches](versions/5.5.5/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tesseract=<version>`), sources in `ported/tesseract/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tesseract`; port one with `scripts/port-update tesseract`.

<details><summary>recipe.sh</summary>

```bash
# Tesseract: optical character recognition -- the LSTM engine and the legacy
# engine, 100+ languages through trained data files, output as text, hOCR,
# ALTO, TSV, searchable PDF; libtesseract (C++ and C API) and the tesseract
# program. The English model is the separate tesseract-data-eng component:
# models are data, chosen per language, and the program needs at least one.
VERSION=5.5.6; GIT=https://github.com/tesseract-ocr/tesseract.git; REF=5.5.6
DEPS="leptonica libarchive libtiff"
RUNTIME_DEPS="tesseract-data-eng"
BUILDSYS=cmake
# - libarchive: models packed in archives; libtiff: multi-page TIFF input;
#   curl off (reading images from URLs: not something an OCR on a device
#   should do on its own);
# - no training tools (they need ICU, Pango and Cairo and are for making
#   models, not using them); no ScrollView debugging viewer (a Java GUI);
# - SIMD: what the compiler supports, chosen at run time (AVX/AVX2/FMA/SSE4.1
#   on x86_64, NEON on aarch64); no -march=native (ENABLE_NATIVE OFF);
# - OpenMP off (upstream default: slower in practice, issue #1662);
# - no precompiled headers or ccache (every build starts clean);
# - LEPT_TIFF_RESULT=0: CMake asks whether Leptonica can write TIFF by
#   running a test program, which a cross build cannot; ports/leptonica is
#   built with TIFF (STRICT_CONF), so the answer is "yes" (exit status 0).
# TESSDATA_PREFIX: without it the compiled-in model directory is "./";
# $PREFIX/share makes it $PREFIX/share/tessdata/, where the configs are
# installed and tesseract-data-eng puts eng.traineddata (the environment
# variable TESSDATA_PREFIX and --tessdata-dir still override it).
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TRAINING_TOOLS=OFF -DGRAPHICS_DISABLED=ON
                   -DDISABLE_CURL=ON -DDISABLE_ARCHIVE=OFF -DDISABLE_TIFF=OFF -DOPENMP_BUILD=OFF
                   -DENABLE_NATIVE=OFF -DENABLE_PRECOMPILED_HEADERS=OFF -DENABLE_CCACHE=OFF
                   -DINSTALL_CONFIGS=ON -DBUILD_TESTS=OFF -DTESSDATA_PREFIX="$PREFIX/share"
                   -DLEPT_TIFF_RESULT=0 -DLEPT_TIFF_RESULT__TRYRUN_OUTPUT= )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
