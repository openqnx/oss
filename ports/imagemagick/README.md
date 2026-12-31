# imagemagick 7.1.2-39

> imagemagick: convert, edit and compose images (magick, MagickCore, Magick++)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/ImageMagick/ImageMagick/archive/refs/tags/7.1.2-39.tar.gz |
| SHA-256 | `963130f248a8282fc5caa3cb65b1dada8cd6092229b08976839a24c9ee5a5f74` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`libpng`](../libpng/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libtiff`](../libtiff/) [`libwebp`](../libwebp/) [`libjxl`](../libjxl/) [`libheif`](../libheif/) [`openjpeg`](../openjpeg/) [`openexr`](../openexr/) [`freetype`](../freetype/) [`fontconfig`](../fontconfig/) [`libraqm`](../libraqm/) [`libxml2`](../libxml2/) [`zlib`](../zlib/) [`bzip2`](../bzip2/) [`xz`](../xz/) [`zstd`](../zstd/) [`lcms2`](../lcms2/) [`libzip`](../libzip/) [`libtool`](../libtool/) [`opencl-headers`](../opencl-headers/) [`opencl-icd-loader`](../opencl-icd-loader/) |
| Run-time dependencies | [`bzip2`](../bzip2/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`imath`](../imath/) [`lcms2`](../lcms2/) [`libheif`](../libheif/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libjxl`](../libjxl/) [`libpng`](../libpng/) [`libraqm`](../libraqm/) [`libtiff`](../libtiff/) [`libtool`](../libtool/) [`libwebp`](../libwebp/) [`libxml2`](../libxml2/) [`libzip`](../libzip/) [`openexr`](../openexr/) [`openjpeg`](../openjpeg/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_imagemagick`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `imagemagick` (programs, shared libraries, run-time data) and `imagemagick-dev` (headers, pkg-config/CMake files, static libraries; needs `imagemagick`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`imagemagick`](https://openqnx.github.io/oss/package/x86_64/imagemagick.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/imagemagick.html)) · [`imagemagick-dev`](https://openqnx.github.io/oss/package/x86_64/imagemagick-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/imagemagick-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add imagemagick` (dependencies come along); one version: `apk add imagemagick=<version>` | `apk del imagemagick` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install imagemagick` (dependencies first) | `oss-get remove imagemagick` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`imagemagick-dev` the same way, by its own name (`apk add imagemagick-dev`, `oss-get install imagemagick-dev`, by hand with its own file and list `imagemagick-dev.list`); remove it before `imagemagick`, which it needs.

```sh
# on the QNX target, as root
apk add imagemagick imagemagick-dev
apk add qnx-test-imagemagick && /usr/local/bin/qnx-port-tests/test_imagemagick    # its on-target test, from tests-8.0.6-<arch>
apk del imagemagick imagemagick-dev qnx-test-imagemagick
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/imagemagick.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/imagemagick.list
rm var/lib/manual/imagemagick.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild imagemagick` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (49 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libpng libjpeg-turbo libtiff libwebp libjxl libheif openjpeg openexr freetype fontconfig libraqm libxml2 zlib bzip2 xz zstd lcms2 libzip libtool opencl-headers opencl-icd-loader
```

<details><summary>Full build chain (49)</summary>

[`aom`](../aom/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`dav1d`](../dav1d/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`highway`](../highway/) [`icu`](../icu/) [`imath`](../imath/) [`lcms2`](../lcms2/) [`libde265`](../libde265/) [`libdeflate`](../libdeflate/) [`libffi`](../libffi/) [`libheif`](../libheif/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libjxl`](../libjxl/) [`libpng`](../libpng/) [`libraqm`](../libraqm/) [`libtiff`](../libtiff/) [`libtool`](../libtool/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libxml2`](../libxml2/) [`libzip`](../libzip/) [`ncurses`](../ncurses/) [`opencl-headers`](../opencl-headers/) [`opencl-icd-loader`](../opencl-icd-loader/) [`openexr`](../openexr/) [`openh264`](../openh264/) [`openjpeg`](../openjpeg/) [`openjph`](../openjph/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`x265`](../x265/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/ImageMagick/ImageMagick/archive/refs/tags/7.1.2-39.tar.gz
mkdir -p dist src/imagemagick
curl -fL -o dist/$(basename $URL) $URL
echo "963130f248a8282fc5caa3cb65b1dada8cd6092229b08976839a24c9ee5a5f74  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/imagemagick --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/imagemagick < ports/imagemagick/patches/0001-no-link-with-opencl.patch
```

**[`0001-no-link-with-opencl.patch`](patches/0001-no-link-with-opencl.patch)** — Do not link with libOpenCL

> This is a change for QNX, where OpenCL is to be used only when a user asks
> for it (MAGICK_OCL_DEVICE). MagickCore loads libOpenCL.so by itself at that
> moment and calls nothing in it directly; linked in, the library would be
> loaded into every program that uses ImageMagick.

Touches: `m4/ax_have_opencl.m4`, `configure` · Upstream status: Inappropriate [packaging choice]

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/imagemagick; B=build/$QNX_ARCH/imagemagick; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # What the build recorded of itself: the target's pkg-config, no build paths.
  sed -i "s#[^ \`\"]*/bin/pkg-config#pkg-config#g" "$STAGE$PREFIX"/bin/Magick{Core,Wand,++}-config
  sed -i -E '/name="(CFLAGS|CPPFLAGS|CXXFLAGS|LDFLAGS|LIBS|PCFLAGS|CONFIGURE|DISTCHECK_CONFIG_FLAGS)"/s/value="[^"]*"/value=""/' \
    "$STAGE$PREFIX"/lib/ImageMagick-*/config-*/configure.xml
  # The license asks for a copy of itself and of the notices with every
  # distribution.
  local l="$STAGE$PREFIX/share/licenses/imagemagick"
  install -Dm644 "$S/LICENSE" "$l/LICENSE"
  install -Dm644 "$S/NOTICE" "$l/NOTICE"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- imagemagick: converts, edits and composes images on the command line ("magick in.png -resize 50% out.jpg", "magick identify", "magick compare") in more than 200 formats, with the C and C++ libraries MagickCore, MagickWand and Magick++. Files do not clash with those of the graphicsmagick component.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH imagemagick`.

### 5. What it installs

411 files under `/usr/local`: 9 shared-library entries, 16 programs, 136 headers.

```
/usr/local/lib/libMagick++-7.Q16HDRI.so
/usr/local/lib/libMagick++-7.Q16HDRI.so.5
/usr/local/lib/libMagick++-7.Q16HDRI.so.5.0.0
/usr/local/lib/libMagickCore-7.Q16HDRI.so
/usr/local/lib/libMagickCore-7.Q16HDRI.so.10
/usr/local/lib/libMagickCore-7.Q16HDRI.so.10.0.3
/usr/local/lib/libMagickWand-7.Q16HDRI.so
/usr/local/lib/libMagickWand-7.Q16HDRI.so.10
/usr/local/lib/libMagickWand-7.Q16HDRI.so.10.0.3
/usr/local/bin/Magick++-config
/usr/local/bin/MagickCore-config
/usr/local/bin/MagickWand-config
/usr/local/bin/animate
/usr/local/bin/compare
/usr/local/bin/composite
/usr/local/bin/conjure
...
```

The complete list is `stage/<arch>/.manifest/imagemagick` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa imagemagick
ls dists/8.0/*/ | grep '^imagemagick-'
```

This writes `imagemagick-<ver>-r0.tar.gz` (run time) and `imagemagick-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add imagemagick
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/imagemagick-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/imagemagick-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_imagemagick`](../../tests/src/) links imagemagick the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-imagemagick`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-imagemagick
/usr/local/bin/qnx-port-tests/test_imagemagick
```

```
== imagemagick ==
  ok   ...
PASS imagemagick
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_imagemagick` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_imagemagick`](../../tests/src/) -- a program linked against imagemagick the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 7.1.2-39
   - gradient -> PNG 64x32
   - …: same pixels back
   - pdf written
   - …: written and read
   - resize 50%, rotate 90: 16x32
   - composite: green on red
   - compare: no difference
   - text drawn ($(basename
   - LICENSE and NOTICE installed

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | imagemagick 7.1.2.39-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/imagemagick-7.1.2.39-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | imagemagick 7.1.2.39-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/imagemagick-7.1.2.39-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | imagemagick 7.1.2.39-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/imagemagick-7.1.2.39-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | imagemagick 7.1.2.39-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/imagemagick-7.1.2.39-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **7.1.2-39**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add imagemagick=<version>`), sources in `ported/imagemagick/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates imagemagick`; port one with `scripts/port-update imagemagick`.

<details><summary>recipe.sh</summary>

```bash
# imagemagick: converts, edits and composes images on the command line
# ("magick in.png -resize 50% out.jpg", "magick identify", "magick compare")
# in more than 200 formats, with the C and C++ libraries MagickCore, MagickWand
# and Magick++. Files do not clash with those of the graphicsmagick component.
VERSION=7.1.2-39
TARBALL=https://github.com/ImageMagick/ImageMagick/archive/refs/tags/7.1.2-39.tar.gz
SHA256=963130f248a8282fc5caa3cb65b1dada8cd6092229b08976839a24c9ee5a5f74
DEPS="libpng libjpeg-turbo libtiff libwebp libjxl libheif openjpeg openexr freetype fontconfig libraqm libxml2 zlib bzip2 xz zstd lcms2 libzip libtool opencl-headers opencl-icd-loader"
BUILDSYS=autotools
CONF_ENV=(
  # QNX's spawnvp() (process.h) is not the Windows one ImageMagick means;
  # fork() and exec() are right for QNX.
  ac_cv_func_spawnvp=no ac_cv_have_linux_sendfile=no )
CONF_ARGS_EXTRA=( --enable-shared --disable-static --with-modules=no
  --with-quantum-depth=16 --enable-hdri --disable-openmp
  # OpenCL is used only when it is asked for: without the environment variable
  # MAGICK_OCL_DEVICE (true, GPU or CPU) everything runs on the CPU. libOpenCL
  # is then loaded at run time (the opencl-icd-loader component).
  --enable-opencl
  # No windows (display, import, animate) and no Perl module.
  --with-x=no --without-perl
  --without-fftw --without-pango --without-djvu --without-jbig --without-lqr
  --without-raw --without-thorvg --without-rsvg --without-dmr --without-gvc
  --sysconfdir=/usr/local/etc )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # What the build recorded of itself: the target's pkg-config, no build paths.
  sed -i "s#[^ \`\"]*/bin/pkg-config#pkg-config#g" "$STAGE$PREFIX"/bin/Magick{Core,Wand,++}-config
  sed -i -E '/name="(CFLAGS|CPPFLAGS|CXXFLAGS|LDFLAGS|LIBS|PCFLAGS|CONFIGURE|DISTCHECK_CONFIG_FLAGS)"/s/value="[^"]*"/value=""/' \
    "$STAGE$PREFIX"/lib/ImageMagick-*/config-*/configure.xml
  # The license asks for a copy of itself and of the notices with every
  # distribution.
  local l="$STAGE$PREFIX/share/licenses/imagemagick"
  install -Dm644 "$S/LICENSE" "$l/LICENSE"
  install -Dm644 "$S/NOTICE" "$l/NOTICE"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
