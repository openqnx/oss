# lvgl 9.6.1

> Light and Versatile Graphics Library: embedded GUI with widgets, drawn by the CPU

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/lvgl/lvgl.git (tag `v9.6.1`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`sdl2`](../sdl2/) [`libjpeg-turbo`](../libjpeg-turbo/) |
| Run-time dependencies | [`libjpeg-turbo`](../libjpeg-turbo/) [`sdl2`](../sdl2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_lvgl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `lvgl` (programs, shared libraries, run-time data) and `lvgl-dev` (headers, pkg-config/CMake files, static libraries; needs `lvgl`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`lvgl`](https://openqnx.github.io/oss/package/x86_64/lvgl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lvgl.html)) · [`lvgl-dev`](https://openqnx.github.io/oss/package/x86_64/lvgl-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lvgl-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add lvgl` (dependencies come along); one version: `apk add lvgl=<version>` | `apk del lvgl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install lvgl` (dependencies first) | `oss-get remove lvgl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`lvgl-dev` the same way, by its own name (`apk add lvgl-dev`, `oss-get install lvgl-dev`, by hand with its own file and list `lvgl-dev.list`); remove it before `lvgl`, which it needs.

```sh
# on the QNX target, as root
apk add lvgl lvgl-dev
apk add qnx-test-lvgl && /usr/local/bin/qnx-port-tests/test_lvgl    # its on-target test, from tests-8.0.6-<arch>-l
apk del lvgl lvgl-dev qnx-test-lvgl
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/lvgl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/lvgl.list
rm var/lib/manual/lvgl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild lvgl` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sdl2 libjpeg-turbo
```

<details><summary>Full build chain (3)</summary>

[`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`sdl2`](../sdl2/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v9.6.1 --recurse-submodules --shallow-submodules \
    https://github.com/lvgl/lvgl.git src/lvgl
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/lvgl < ports/lvgl/patches/0001-qnx-dirent-and-strerror.patch
```

**[`0001-qnx-dirent-and-strerror.patch`](patches/0001-qnx-dirent-and-strerror.patch)** — QNX: directory entries without d_type, <string.h> in the Screen driver

> - fs/lv_fs_posix.c: QNX's struct dirent has no d_type; ask fstatat() whether an
>   entry is a directory (their names get a leading "/").
> - drivers/qnx/lv_qnx.c: strerror() was used without its declaration, so its
>   pointer went through an int and the first error message would have crashed.

Touches: `src/drivers/qnx/lv_qnx.c`, `src/fs/lv_fs_posix.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/lvgl -B build/$QNX_ARCH/lvgl -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DLV_BUILD_CONF_DIR= \
      -DLV_BUILD_SET_CONFIG_OPTS=ON \
      -DLV_FETCH_DEPENDENCIES=OFF \
      -DCONFIG_LV_BUILD_DEMOS=OFF \
      -DCONFIG_LV_BUILD_EXAMPLES=OFF \
      -DCONFIG_LV_USE_THORVG=OFF \
      -DCONFIG_LV_USE_THORVG_INTERNAL=OFF \
      -DPython_EXECUTABLE=/usr/bin/python3 \
      -DSDL2_DIR="$WS/pkgroot/$QNX_ARCH/sdl2$PREFIX/lib/cmake/SDL2" \
      -DCMAKE_SHARED_LINKER_FLAGS_RELEASE=-lscreen
cmake --build build/$QNX_ARCH/lvgl -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/lvgl
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- LVGL: graphical user interfaces for embedded devices. LVGL is configured when it is compiled (lv_conf.h). A program that has its own configuration still compiles LVGL's sources itself; this is one shared library for everyone else, with the lv_conf.h it was built with installed next to the headers (as the Linux distributions do). Display and input drivers: - lv_qnx_window_create(): LVGL's own QNX Screen driver; - lv_sdl_window_create(): SDL2, for programs written for a PC simulator, and for running without a display (SDL_VIDEODRIVER=dummy). Both show a buffer that LVGL's software renderer drew: no GPU is asked for. libSDL2 links libscreen.so.1 already, so the Screen driver adds no library that a target would not need anyway.
- lv_conf.h from upstream's template; every setting that differs is here.
- LV_BUILD_SET_CONFIG_OPTS: the build reads lv_conf.h to find which system libraries it needs. Nothing is downloaded. SDL2 from the sdl2 component's own package root: sdl2-compat installs the same files over it in staging.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH lvgl`.

### 5. What it installs

222 files under `/usr/local`: 3 shared-library entries, 214 headers.

```
/usr/local/lib/liblvgl.so
/usr/local/lib/liblvgl.so.9
/usr/local/lib/liblvgl.so.9.6.1
```

The complete list is `stage/<arch>/.manifest/lvgl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa lvgl
ls dists/8.0/*/ | grep '^lvgl-'
```

This writes `lvgl-<ver>-r0.tar.gz` (run time) and `lvgl-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add lvgl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/lvgl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/lvgl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_lvgl`](../../tests/src/) links lvgl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-lvgl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-lvgl
/usr/local/bin/qnx-port-tests/test_lvgl
```

```
== lvgl ==
  ok   ...
PASS lvgl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_lvgl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_lvgl`](../../tests/src/) -- a program linked against lvgl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - display
   - background colour in the corners
   - rectangle 40x30 at (10, 20), exact edges
   - pointer press and release: one click
   - QR code
   - file system driver: a directory is listed as /inner
   - SDL window on the dummy driver
   - SDL display 80 pixels wide, drawn without a GPU

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lvgl 9.6.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/lvgl-9.6.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lvgl 9.6.1-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/lvgl-9.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lvgl 9.6.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/lvgl-9.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lvgl 9.6.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/lvgl-9.6.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **9.6.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add lvgl=<version>`), sources in `ported/lvgl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates lvgl`; port one with `scripts/port-update lvgl`.

<details><summary>recipe.sh</summary>

```bash
# LVGL: graphical user interfaces for embedded devices.
# LVGL is configured when it is compiled (lv_conf.h). A program that has its
# own configuration still compiles LVGL's sources itself; this is one shared
# library for everyone else, with the lv_conf.h it was built with installed
# next to the headers (as the Linux distributions do).
# Display and input drivers:
# - lv_qnx_window_create(): LVGL's own QNX Screen driver;
# - lv_sdl_window_create(): SDL2, for programs written for a PC simulator, and
#   for running without a display (SDL_VIDEODRIVER=dummy).
# Both show a buffer that LVGL's software renderer drew: no GPU is asked for.
# libSDL2 links libscreen.so.1 already, so the Screen driver adds no library
# that a target would not need anyway.
VERSION=9.6.1; GIT=https://github.com/lvgl/lvgl.git; REF=v9.6.1
DEPS="sdl2 libjpeg-turbo"
BUILDSYS=cmake
# lv_conf.h from upstream's template; every setting that differs is here.
do_patch() {
  local c="$SRCROOT/lv_conf.h" kv k v
  sed 's|^#if 0 /\* Set this to "1" to enable content \*/|#if 1|' "$SRCROOT/lv_conf_template.h" > "$c" || return 1
  # C library, POSIX threads, 32-bit colour (both drivers need it).
  # Decoders: PNG (LodePNG), BMP, GIF inside LVGL; JPEG through libjpeg-turbo.
  # LV_SDL_ACCELERATED 0 with the software backend: SDL's software renderer.
  # LV_SDL_DIRECT_EXIT 0: a library must not call exit() when a window closes.
  for kv in LV_USE_STDLIB_MALLOC=LV_STDLIB_CLIB LV_USE_STDLIB_STRING=LV_STDLIB_CLIB \
      LV_USE_STDLIB_SPRINTF=LV_STDLIB_CLIB LV_USE_OS=LV_OS_PTHREAD \
      LV_COLOR_FORMAT_DEFAULT=LV_COLOR_FORMAT_XRGB8888 LV_DRAW_THREAD_STACK_SIZE=65536 \
      LV_USE_DRAW_SW_COMPLEX_GRADIENTS=1 LV_USE_FLOAT=1 LV_USE_SNAPSHOT=1 LV_USE_OBJ_NAME=1 \
      LV_USE_TRANSLATION=1 LV_USE_GRIDNAV=1 LV_USE_LOG=1 LV_LOG_PRINTF=1 \
      LV_USE_LODEPNG=1 LV_USE_BMP=1 LV_USE_GIF=1 LV_USE_LIBJPEG_TURBO=1 LV_USE_LZ4=1 LV_USE_RLE=1 \
      LV_USE_QRCODE=1 LV_USE_BARCODE=1 LV_USE_TINY_TTF=1 LV_TINY_TTF_FILE_SUPPORT=1 \
      LV_USE_FONT_COMPRESSED=1 LV_USE_BIDI=1 LV_USE_ARABIC_PERSIAN_CHARS=1 \
      LV_FONT_MONTSERRAT_12=1 LV_FONT_MONTSERRAT_16=1 LV_FONT_MONTSERRAT_18=1 LV_FONT_MONTSERRAT_20=1 \
      LV_FONT_MONTSERRAT_24=1 LV_FONT_MONTSERRAT_28=1 LV_FONT_MONTSERRAT_32=1 LV_FONT_MONTSERRAT_48=1 \
      LV_USE_FS_POSIX=1 "LV_FS_POSIX_LETTER='A'" \
      LV_USE_QNX=1 LV_QNX_BUF_COUNT=2 \
      LV_USE_SDL=1 LV_SDL_AUTO_BACKEND=0 LV_SDL_ACCELERATED=0 LV_SDL_DIRECT_EXIT=0 \
      LV_BUILD_EXAMPLES=0 LV_BUILD_DEMOS=0; do
    k=${kv%%=*}; v=${kv#*=}
    grep -q "^ *#define $k " "$c" || { echo "lv_conf_template.h has no $k"; return 1; }
    sed -i "s|^\( *\)#define $k .*|\1#define $k $v|" "$c" || return 1
  done
}
# LV_BUILD_SET_CONFIG_OPTS: the build reads lv_conf.h to find which system
# libraries it needs. Nothing is downloaded. SDL2 from the sdl2 component's own
# package root: sdl2-compat installs the same files over it in staging.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DLV_BUILD_CONF_DIR= -DLV_BUILD_SET_CONFIG_OPTS=ON
                   -DLV_FETCH_DEPENDENCIES=OFF -DCONFIG_LV_BUILD_DEMOS=OFF -DCONFIG_LV_BUILD_EXAMPLES=OFF
                   -DCONFIG_LV_USE_THORVG=OFF -DCONFIG_LV_USE_THORVG_INTERNAL=OFF
                   -DPython_EXECUTABLE=/usr/bin/python3
                   -DSDL2_DIR="$WS/pkgroot/$QNX_ARCH/sdl2$PREFIX/lib/cmake/SDL2"
                   -DCMAKE_SHARED_LINKER_FLAGS_RELEASE=-lscreen )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
