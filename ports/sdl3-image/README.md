# sdl3-image 3.4.10

> Image loading and saving library for SDL3

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/SDL_image.git (tag `release-3.4.10`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`sdl3`](../sdl3/) [`libpng`](../libpng/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libtiff`](../libtiff/) [`libwebp`](../libwebp/) [`libavif`](../libavif/) [`libjxl`](../libjxl/) |
| Run-time dependencies | [`libavif`](../libavif/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libjxl`](../libjxl/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libwebp`](../libwebp/) [`sdl3`](../sdl3/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdl3_image`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sdl3-image` (programs, shared libraries, run-time data) and `sdl3-image-dev` (headers, pkg-config/CMake files, static libraries; needs `sdl3-image`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sdl3-image`](https://openqnx.github.io/oss/package/x86_64/sdl3-image.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3-image.html)) · [`sdl3-image-dev`](https://openqnx.github.io/oss/package/x86_64/sdl3-image-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3-image-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sdl3-image` (dependencies come along); one version: `apk add sdl3-image=<version>` | `apk del sdl3-image` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sdl3-image` (dependencies first) | `oss-get remove sdl3-image` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sdl3-image-dev` the same way, by its own name (`apk add sdl3-image-dev`, `oss-get install sdl3-image-dev`, by hand with its own file and list `sdl3-image-dev.list`); remove it before `sdl3-image`, which it needs.

```sh
# on the QNX target, as root
apk add sdl3-image sdl3-image-dev
apk add qnx-test-sdl3-image && /usr/local/bin/qnx-port-tests/test_sdl3_image    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sdl3-image sdl3-image-dev qnx-test-sdl3-image
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sdl3-image.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sdl3-image.list
rm var/lib/manual/sdl3-image.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sdl3-image` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (47 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sdl3 libpng libjpeg-turbo libtiff libwebp libavif libjxl
```

<details><summary>Full build chain (47)</summary>

[`aom`](../aom/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`dav1d`](../dav1d/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`highway`](../highway/) [`lcms2`](../lcms2/) [`libavif`](../libavif/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libjxl`](../libjxl/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcursor`](../libxcursor/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxscrnsaver`](../libxscrnsaver/) [`libxtst`](../libxtst/) [`libyuv`](../libyuv/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sdl3`](../sdl3/) [`sqlite`](../sqlite/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-3.4.10 --recurse-submodules --shallow-submodules \
    https://github.com/libsdl-org/SDL_image.git src/sdl3-image
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sdl3-image < ports/sdl3-image/patches/0001-webp-lossless-argb.patch
```

**[`0001-webp-lossless-argb.patch`](patches/0001-webp-lossless-argb.patch)** — Lossless WebP saving: import the surface as ARGB, not YUV

> IMG_SaveWEBP() and IMG_SaveWEBP_IO() select lossless WebP at quality 100
> (config.lossless), but import the surface with WebPPictureImportRGBA() on a
> picture whose use_argb is 0. libwebp then stores the picture as YUV 4:2:0,
> and the lossless encoder works from that already-subsampled copy: a
> "lossless" file that does not give back the pixels it was made from (seen
> in the SDL3_image test: 1682 of 3072 pixels changed, black became 75,0,0).
> The animation encoder in the same file already sets use_argb from
> config.lossless; this does the same for single images, and sets exact so
> that lossless also keeps the colour of fully transparent pixels. Lossy
> encoding (quality < 100) is unchanged.

Touches: `src/IMG_webp.c` · Upstream status: Pending (upstream main has the same code, checked 2026-12-20)

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sdl3-image -B build/$QNX_ARCH/sdl3-image -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DSDLIMAGE_SAMPLES=OFF \
      -DSDLIMAGE_TESTS=OFF \
      -DSDLIMAGE_DEPS_SHARED=OFF \
      -DSDLIMAGE_VENDORED=OFF \
      -DSDLIMAGE_STRICT=ON \
      -DSDLIMAGE_BACKEND_STB=OFF \
      -DSDLIMAGE_BACKEND_IMAGEIO=OFF \
      -DSDLIMAGE_JXL=ON \
      -DSDLIMAGE_AVIF=ON \
      -DSDLIMAGE_TIF=ON \
      -DSDLIMAGE_WEBP=ON
cmake --build build/$QNX_ARCH/sdl3-image -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdl3-image
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- SDL3_image: image loading (and saving) for SDL3, the SDL3 counterpart of sdl2-image. A separate library with its own soname (libSDL3_image.so.0), headers (SDL3_image/) and CMake package, so it installs next to sdl2-image.
- The same formats as sdl2-image, through the same ported libraries: PNG (libpng, so APNG too), JPEG (libjpeg-turbo, not the bundled stb_image: SDLIMAGE_BACKEND_STB=OFF, as sdl2-image does), TIFF, WebP, AVIF and JPEG XL. Linked, not dlopened (SDLIMAGE_DEPS_SHARED=OFF): a library loaded by name at run time is invisible to the package's dependencies. No vendored copies (SDLIMAGE_VENDORED=OFF), and SDLIMAGE_STRICT=ON makes a missing one a configure error instead of a silently smaller library. The formats SDL_image decodes itself (BMP, GIF, ICO/CUR, ANI, LBM, PCX, PNM, QOI, SVG through the bundled nanosvg, TGA, XCF, XPM, XV) need nothing. JPEG XL is off upstream by default; on here as in sdl2-image. Samples and tests are not installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sdl3-image`.

### 5. What it installs

12 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libSDL3_image.so
/usr/local/lib/libSDL3_image.so.0
/usr/local/lib/libSDL3_image.so.0.4.10
```

The complete list is `stage/<arch>/.manifest/sdl3-image` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sdl3-image
ls dists/8.0/*/ | grep '^sdl3-image-'
```

This writes `sdl3-image-<ver>-r0.tar.gz` (run time) and `sdl3-image-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sdl3-image
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sdl3-image-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sdl3-image-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdl3_image`](../../tests/src/) links sdl3-image the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdl3-image`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdl3-image
/usr/local/bin/qnx-port-tests/test_sdl3_image
```

```
== sdl3-image ==
  ok   ...
PASS sdl3-image
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdl3_image` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdl3_image`](../../tests/src/) -- a program linked against sdl3-image the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SDL3_image version 3.4
   - linked against SDL 3
   - SDL_Init(0)
   - reference picture drawn
   - IMG_SavePNG_IO wrote a PNG
   - PNG signature
   - IMG_isPNG yes, IMG_isJPG/IMG_isBMP no
   - PNG loads back 64x48
   - PNG round trip: every pixel and alpha equal
   - IMG_SavePNG to a file
   - IMG_Load(path) returns the same pixels
   - IMG_SaveBMP_IO + IMG_isBMP
   - BMP round trip: pixels and alpha equal
   - IMG_SaveTGA_IO
   - TGA round trip: pixels and alpha equal
   - IMG_SaveWEBP_IO (lossless) + IMG_isWEBP
   - lossless WebP round trip: pixels and alpha equal
   - IMG_SaveJPG_IO + IMG_isJPG
   - JPEG loads back 64x48
   - JPEG quadrant colours within 12
   - IMG_SaveGIF_IO + IMG_isGIF
   - GIF round trip: the five colours exact
   - hand-written TIFF: IMG_isTIF
   - TIFF loads 2x2
   - TIFF pixels red, green, blue, white
   - ... and 10 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-image 3.4.10-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-image-3.4.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-image 3.4.10-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/sdl3-image-3.4.10-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.4.10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdl3-image=<version>`), sources in `ported/sdl3-image/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdl3-image`; port one with `scripts/port-update sdl3-image`.

<details><summary>recipe.sh</summary>

```bash
# SDL3_image: image loading (and saving) for SDL3, the SDL3 counterpart of
# sdl2-image. A separate library with its own soname (libSDL3_image.so.0),
# headers (SDL3_image/) and CMake package, so it installs next to sdl2-image.
VERSION=3.4.10; GIT=https://github.com/libsdl-org/SDL_image.git; REF=release-3.4.10
DEPS="sdl3 libpng libjpeg-turbo libtiff libwebp libavif libjxl"
# The same formats as sdl2-image, through the same ported libraries:
# PNG (libpng, so APNG too), JPEG (libjpeg-turbo, not the bundled stb_image:
# SDLIMAGE_BACKEND_STB=OFF, as sdl2-image does), TIFF, WebP, AVIF and JPEG XL.
# Linked, not dlopened (SDLIMAGE_DEPS_SHARED=OFF): a library loaded by name
# at run time is invisible to the package's dependencies. No vendored copies
# (SDLIMAGE_VENDORED=OFF), and SDLIMAGE_STRICT=ON makes a missing one a
# configure error instead of a silently smaller library. The formats SDL_image
# decodes itself (BMP, GIF, ICO/CUR, ANI, LBM, PCX, PNM, QOI, SVG through the
# bundled nanosvg, TGA, XCF, XPM, XV) need nothing. JPEG XL is off upstream by
# default; on here as in sdl2-image. Samples and tests are not installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DSDLIMAGE_SAMPLES=OFF -DSDLIMAGE_TESTS=OFF
                   -DSDLIMAGE_DEPS_SHARED=OFF -DSDLIMAGE_VENDORED=OFF -DSDLIMAGE_STRICT=ON
                   -DSDLIMAGE_BACKEND_STB=OFF -DSDLIMAGE_BACKEND_IMAGEIO=OFF
                   -DSDLIMAGE_JXL=ON -DSDLIMAGE_AVIF=ON -DSDLIMAGE_TIF=ON -DSDLIMAGE_WEBP=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
