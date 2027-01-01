# ghostscript 10.08.1

> PostScript and PDF interpreter and converter (gs, ps2pdf, libgs) with printer and image drivers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10081/ghostscript-10.08.1.tar.xz |
| SHA-256 | `d0fd005b1c4bdefdc7f4810c944854475579cd0d64dfdb4aca45203d8744eca8` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`freetype`](../freetype/) [`libpng`](../libpng/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libtiff`](../libtiff/) [`openjpeg`](../openjpeg/) [`zlib`](../zlib/) [`brotli`](../brotli/) [`fontconfig`](../fontconfig/) [`cups`](../cups/) [`libpaper`](../libpaper/) |
| Run-time dependencies | [`avahi`](../avahi/) [`brotli`](../brotli/) [`cups`](../cups/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpaper`](../libpaper/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libxcrypt`](../libxcrypt/) [`openjpeg`](../openjpeg/) [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ghostscript`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ghostscript` (programs, shared libraries, run-time data) and `ghostscript-dev` (headers, pkg-config/CMake files, static libraries; needs `ghostscript`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ghostscript`](https://openqnx.github.io/oss/package/x86_64/ghostscript.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ghostscript.html)) · [`ghostscript-dev`](https://openqnx.github.io/oss/package/x86_64/ghostscript-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ghostscript-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ghostscript` (dependencies come along); one version: `apk add ghostscript=<version>` | `apk del ghostscript` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ghostscript` (dependencies first) | `oss-get remove ghostscript` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ghostscript-dev` the same way, by its own name (`apk add ghostscript-dev`, `oss-get install ghostscript-dev`, by hand with its own file and list `ghostscript-dev.list`); remove it before `ghostscript`, which it needs.

```sh
# on the QNX target, as root
apk add ghostscript ghostscript-dev
apk add qnx-test-ghostscript && /usr/local/bin/qnx-port-tests/test_ghostscript    # its on-target test, from tests-8.0.6-<arch>-g
apk del ghostscript ghostscript-dev qnx-test-ghostscript
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ghostscript.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ghostscript.list
rm var/lib/manual/ghostscript.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ghostscript` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (34 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild freetype libpng libjpeg-turbo libtiff openjpeg zlib brotli fontconfig cups libpaper
```

<details><summary>Full build chain (34)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cups`](../cups/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`lcms2`](../lcms2/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpaper`](../libpaper/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) [`openjpeg`](../openjpeg/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10081/ghostscript-10.08.1.tar.xz
mkdir -p dist src/ghostscript
curl -fL -o dist/$(basename $URL) $URL
echo "d0fd005b1c4bdefdc7f4810c944854475579cd0d64dfdb4aca45203d8744eca8  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ghostscript --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ghostscript < ports/ghostscript/patches/0001-qnx-shared-library.patch
```

**[`0001-qnx-shared-library.patch`](patches/0001-qnx-shared-library.patch)** — Build libgs.so on QNX like on Linux (configure host cases).

> configure picks the flags for building libgs.so by host: only Linux/GNU
> (and macOS, Windows, Solaris ...) get "-shared -Wl,-soname=libgs.so.10"
> (GS_DYNAMIC_LDFLAGS) and SO_LIB_EXT=.so. For x86_64-pc-nto-qnx8.0.0 the
> variables stay empty and "make so" links libgs.so.10.08 as an executable
> (crt1.o: undefined reference to main). QNX uses the same ELF shared
> libraries, sonames and GCC flags as Linux, so its host triplet joins the
> Linux branch for the compiler flags, the shared library and dynamic
> device settings (not for the prebuilt Linux SmartOffice library).
> configure.ac and the generated configure are changed alike.

Touches: `configure`, `configure.ac` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ghostscript; B=build/$QNX_ARCH/ghostscript; mkdir -p $B
```

```bash
do_patch() {
  rm -rf "$SRCROOT"/freetype "$SRCROOT"/jpeg "$SRCROOT"/libpng "$SRCROOT"/tiff \
         "$SRCROOT"/openjpeg "$SRCROOT"/leptonica "$SRCROOT"/tesseract
}
```

```bash
do_configure() {
  cp -a "$S"/. "$B"/ && cd "$B" || return 1
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
  CPPFLAGS="-D_QNX_SOURCE -isystem $STAGE$PREFIX/include" \
  CFLAGS="-O2 -D_QNX_SOURCE -iquote ./base -isystem $STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS $CFLAGS_APPEND" \
  LDFLAGS="-Wl,--push-state,--no-as-needed,-lc,--pop-state -L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lsocket -lm $LDFLAGS_APPEND" \
  CCAUX=gcc PKGCONFIG="$PKG_CONFIG" CUPSCONFIG="$STAGE$PREFIX/bin/cups-config" \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" \
    --without-local-zlib --without-local-brotli --with-system-libtiff \
    --enable-fontconfig --enable-cups --enable-openjpeg --disable-dbus --disable-gtk --without-x \
    --without-libidn --with-libpaper --without-tesseract --without-pdftoraster \
    --with-memory-alignment=8 --with-drivers=ALL
}
```

```bash
do_build() { cd "$B" && make -j"$(nproc)" so; }
```

```bash
do_install() {
  cd "$B" && make DESTDIR="$STAGE" soinstall || return 1
  mv "$STAGE$PREFIX/bin/gsc" "$STAGE$PREFIX/bin/gs" || return 1
  rm -f "$STAGE$PREFIX/bin/gsx"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GPL Ghostscript: the PostScript and PDF interpreter -- gs (renders and converts PostScript, EPS and PDF: to PDF/PDF-A/PS through pdfwrite and ps2write, to PNG/JPEG/TIFF/PNM/BMP/PCX rasters, to printer languages), the ps2pdf/pdf2ps/eps2eps/ps2ps/... scripts, and libgs with its C API (ghostscript/iapi.h) -- which libspectre (evince's PostScript backend) links -- plus the printer drivers (PCL, ESC/P, IJS, CUPS raster/PWG/URF) cups-filters' gstoraster/gstopxl and foomatic use. The PostScript init files and the URW base 35 Type 1 fonts are compiled into the library (COMPILE_INITS): gs runs with no data files installed.
- The release archive carries its own copies of freetype, libjpeg, libpng, libtiff, OpenJPEG, Leptonica and Tesseract. Remove them so that configure takes the components above (one copy of each library on the system, fixed in one place), as Debian and Fedora do. Kept: lcms2mt (Artifex's thread-safe fork of lcms2, no other user), jbig2dec, extract, ijs and the gdevcups driver sources; zlib and brotli stay in the tree because the build-machine tools (genarch, mkromfs, ...) are built from them when cross compiling, while --without-local-zlib/--without-local-brotli make the target library use the system ones.
- Ghostscript builds only inside its source tree, so the build directory gets a copy. configure cross-builds by itself: with --host differing from the build machine it configures a second time for the auxiliary programs that run during the build (CCAUX: the build machine's gcc) and derives arch.h from configure tests instead of running genarch on the target. - CPP is not set (unlike the default autotools step): an exported CPP would reach the auxiliary configure and make it probe QNX's headers for the build machine's compiler; - "-iquote ./base": Ghostscript's own headers first for #include "...": the staging tree has a libmd-style sha2.h (SHA2_CTX) and md5.h, and its include directory comes before -I./base on the compile line (CFLAGS and the pkg-config flags of the libraries), so pdf/pdf_sec.c got the wrong "sha2.h" (no SHA256_CTX) and did not compile. The staging headers come in with -isystem for the same reason; - PKGCONFIG: configure ignores pkg-config when cross compiling unless told which one to use (ours answers for the staging tree); CUPSCONFIG likewise (the staged cups-config names the target paths); - memory alignment 8: the cross default is 4, wrong for 64-bit targets; - no X11, GTK (the gsx viewer) or D-Bus; no libidn (only the old libidn 1 is supported: no SASLprep of PDF passwords); no OCR devices (Tesseract built in: --without-tesseract); --without-pdftoraster: cups-filters installs CUPS's pdftoraster filter, Ghostscript's would clash with it; - every output device (--with-drivers=ALL, the default).
- libgs.so and gsc (gs linked against it), not the static gs: libspectre and other programs share the one library.
- soinstall: libgs, its headers, gsc/gsx, the ps2pdf-style scripts, man pages and documentation. gsc becomes gs (what the scripts and every caller run), as in the distributions; gsx is the GTK viewer variant and is not built without GTK.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ghostscript`.

### 5. What it installs

215 files under `/usr/local`: 3 shared-library entries, 26 programs, 4 headers.

```
/usr/local/lib/libgs.so
/usr/local/lib/libgs.so.10
/usr/local/lib/libgs.so.10.08
/usr/local/bin/dvipdf
/usr/local/bin/eps2eps
/usr/local/bin/gs
/usr/local/bin/gsbj
/usr/local/bin/gsdj
/usr/local/bin/gsdj500
/usr/local/bin/gslj
/usr/local/bin/gslp
/usr/local/bin/gsnd
/usr/local/bin/lprsetup.sh
/usr/local/bin/pdf2dsc
/usr/local/bin/pdf2ps
/usr/local/bin/pf2afm
...
```

The complete list is `stage/<arch>/.manifest/ghostscript` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ghostscript
ls dists/8.0/*/ | grep '^ghostscript-'
```

This writes `ghostscript-<ver>-r0.tar.gz` (run time) and `ghostscript-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ghostscript
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ghostscript-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ghostscript-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ghostscript`](../../tests/src/) links ghostscript the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ghostscript`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ghostscript
/usr/local/bin/qnx-port-tests/test_ghostscript
```

```
== ghostscript ==
  ok   ...
PASS ghostscript
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ghostscript` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ghostscript`](../../tests/src/) -- a program linked against ghostscript the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - gs --version: …
   - gs -h: pdfwrite ps2write png16m ppmraw tiffg4 jpeg txtwrite bbox inkcov cups
   - PS at 72 dpi: …, rectangle …, circle …, outside …
   - PS at 144 dpi: …, rectangle …
   - ps2pdf: …
   - txtwrite of the PDF: \
   - Helvetica and Times-Roman are the URW fonts: …
   - PDF to PNG: signature, IHDR …x…
   - PDF to PPM: the rectangle is …
   - two-page document: the PDF has … pages
   - -dFirstPage=2 -dLastPage=2: one page, its blue square …
   - pdf2ps: PostScript that renders the rectangle … again
   - bbox device: HiResBoundingBox … (50 60 90 90 +- 0.1)
   - inkcov of a cyan page: …
   - tiffg4 and jpeg devices: TIFF and JPEG files
   - SAFER: reading /etc/passwd refused (invalidfileaccess)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/ghostscript-10.08.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/ghostscript-10.08.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/ghostscript-10.08.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ghostscript-10.08.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/ghostscript-10.08.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/ghostscript-10.08.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ghostscript-10.08.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ghostscript 10.08.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/ghostscript-10.08.1-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **10.08.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ghostscript=<version>`), sources in `ported/ghostscript/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ghostscript`; port one with `scripts/port-update ghostscript`.

<details><summary>recipe.sh</summary>

```bash
# GPL Ghostscript: the PostScript and PDF interpreter -- gs (renders and
# converts PostScript, EPS and PDF: to PDF/PDF-A/PS through pdfwrite and
# ps2write, to PNG/JPEG/TIFF/PNM/BMP/PCX rasters, to printer languages), the
# ps2pdf/pdf2ps/eps2eps/ps2ps/... scripts, and libgs with its C API
# (ghostscript/iapi.h) -- which libspectre (evince's PostScript backend)
# links -- plus the printer drivers (PCL, ESC/P, IJS, CUPS raster/PWG/URF)
# cups-filters' gstoraster/gstopxl and foomatic use. The PostScript init files
# and the URW base 35 Type 1 fonts are compiled into the library
# (COMPILE_INITS): gs runs with no data files installed.
VERSION=10.08.1
TARBALL=https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10081/ghostscript-10.08.1.tar.xz
SHA256=d0fd005b1c4bdefdc7f4810c944854475579cd0d64dfdb4aca45203d8744eca8
DEPS="freetype libpng libjpeg-turbo libtiff openjpeg zlib brotli fontconfig cups libpaper"
BUILDSYS=autotools

# The release archive carries its own copies of freetype, libjpeg, libpng,
# libtiff, OpenJPEG, Leptonica and Tesseract. Remove them so that configure
# takes the components above (one copy of each library on the system, fixed
# in one place), as Debian and Fedora do. Kept: lcms2mt (Artifex's
# thread-safe fork of lcms2, no other user), jbig2dec, extract, ijs and the
# gdevcups driver sources; zlib and brotli stay in the tree because the
# build-machine tools (genarch, mkromfs, ...) are built from them when cross
# compiling, while --without-local-zlib/--without-local-brotli make the
# target library use the system ones.
do_patch() {
  rm -rf "$SRCROOT"/freetype "$SRCROOT"/jpeg "$SRCROOT"/libpng "$SRCROOT"/tiff \
         "$SRCROOT"/openjpeg "$SRCROOT"/leptonica "$SRCROOT"/tesseract
}

# Ghostscript builds only inside its source tree, so the build directory gets
# a copy. configure cross-builds by itself: with --host differing from the
# build machine it configures a second time for the auxiliary programs that
# run during the build (CCAUX: the build machine's gcc) and derives arch.h
# from configure tests instead of running genarch on the target.
# - CPP is not set (unlike the default autotools step): an exported CPP would
#   reach the auxiliary configure and make it probe QNX's headers for the
#   build machine's compiler;
# - "-iquote ./base": Ghostscript's own headers first for #include "...":
#   the staging tree has a libmd-style sha2.h (SHA2_CTX) and md5.h, and its
#   include directory comes before -I./base on the compile line (CFLAGS and
#   the pkg-config flags of the libraries), so pdf/pdf_sec.c got the wrong
#   "sha2.h" (no SHA256_CTX) and did not compile. The staging headers come in
#   with -isystem for the same reason;
# - PKGCONFIG: configure ignores pkg-config when cross compiling unless told
#   which one to use (ours answers for the staging tree); CUPSCONFIG likewise
#   (the staged cups-config names the target paths);
# - memory alignment 8: the cross default is 4, wrong for 64-bit targets;
# - no X11, GTK (the gsx viewer) or D-Bus; no libidn (only the old libidn 1
#   is supported: no SASLprep of PDF passwords); no OCR devices (Tesseract
#   built in: --without-tesseract); --without-pdftoraster: cups-filters
#   installs CUPS's pdftoraster filter, Ghostscript's would clash with it;
# - every output device (--with-drivers=ALL, the default).
do_configure() {
  cp -a "$S"/. "$B"/ && cd "$B" || return 1
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
  CPPFLAGS="-D_QNX_SOURCE -isystem $STAGE$PREFIX/include" \
  CFLAGS="-O2 -D_QNX_SOURCE -iquote ./base -isystem $STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS $CFLAGS_APPEND" \
  LDFLAGS="-Wl,--push-state,--no-as-needed,-lc,--pop-state -L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lsocket -lm $LDFLAGS_APPEND" \
  CCAUX=gcc PKGCONFIG="$PKG_CONFIG" CUPSCONFIG="$STAGE$PREFIX/bin/cups-config" \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" \
    --without-local-zlib --without-local-brotli --with-system-libtiff \
    --enable-fontconfig --enable-cups --enable-openjpeg --disable-dbus --disable-gtk --without-x \
    --without-libidn --with-libpaper --without-tesseract --without-pdftoraster \
    --with-memory-alignment=8 --with-drivers=ALL
}
# libgs.so and gsc (gs linked against it), not the static gs: libspectre and
# other programs share the one library.
do_build() { cd "$B" && make -j"$(nproc)" so; }
# soinstall: libgs, its headers, gsc/gsx, the ps2pdf-style scripts, man
# pages and documentation. gsc becomes gs (what the scripts and every caller
# run), as in the distributions; gsx is the GTK viewer variant and is
# not built without GTK.
do_install() {
  cd "$B" && make DESTDIR="$STAGE" soinstall || return 1
  mv "$STAGE$PREFIX/bin/gsc" "$STAGE$PREFIX/bin/gs" || return 1
  rm -f "$STAGE$PREFIX/bin/gsx"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
