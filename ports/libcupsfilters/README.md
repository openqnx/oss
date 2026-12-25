# libcupsfilters 2.2.1

> OpenPrinting CUPS filter functions library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/OpenPrinting/libcupsfilters/releases/download/2.2.1/libcupsfilters-2.2.1.tar.xz |
| SHA-256 | `0a22b849d5068c4c86b20fbb4192d3faa3dabcc9ee844c8fd73710ed821d4860` |
| Build system | GNU Autotools |
| QNX patches | 4 |
| Build dependencies | [`cups`](../cups/) [`pdfio`](../pdfio/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`lcms2`](../lcms2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`zlib`](../zlib/) [`libexif`](../libexif/) |
| Run-time dependencies | [`cups`](../cups/) [`fontconfig`](../fontconfig/) [`lcms2`](../lcms2/) [`libexif`](../libexif/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`pdfio`](../pdfio/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libcupsfilters`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libcupsfilters` (programs, shared libraries, run-time data) and `libcupsfilters-dev` (headers, pkg-config/CMake files, static libraries; needs `libcupsfilters`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libcupsfilters`](https://openqnx.github.io/oss/package/x86_64/libcupsfilters.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libcupsfilters.html)) · [`libcupsfilters-dev`](https://openqnx.github.io/oss/package/x86_64/libcupsfilters-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libcupsfilters-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libcupsfilters` (dependencies come along); one version: `apk add libcupsfilters=<version>` | `apk del libcupsfilters` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libcupsfilters` (dependencies first) | `oss-get remove libcupsfilters` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libcupsfilters-dev` the same way, by its own name (`apk add libcupsfilters-dev`, `oss-get install libcupsfilters-dev`, by hand with its own file and list `libcupsfilters-dev.list`); remove it before `libcupsfilters`, which it needs.

```sh
# on the QNX target, as root
apk add libcupsfilters libcupsfilters-dev
apk add qnx-test-libcupsfilters && /usr/local/bin/qnx-port-tests/test_libcupsfilters    # its on-target test, from tests-8.0.6-<arch>-l
apk del libcupsfilters libcupsfilters-dev qnx-test-libcupsfilters
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libcupsfilters.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libcupsfilters.list
rm var/lib/manual/libcupsfilters.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libcupsfilters` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild cups pdfio fontconfig freetype lcms2 libjpeg-turbo libpng libtiff zlib libexif
```

<details><summary>Full build chain (34)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cups`](../cups/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`lcms2`](../lcms2/) [`libdaemon`](../libdaemon/) [`libexif`](../libexif/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`pdfio`](../pdfio/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/OpenPrinting/libcupsfilters/releases/download/2.2.1/libcupsfilters-2.2.1.tar.xz
mkdir -p dist src/libcupsfilters
curl -fL -o dist/$(basename $URL) $URL
echo "0a22b849d5068c4c86b20fbb4192d3faa3dabcc9ee844c8fd73710ed821d4860  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libcupsfilters --strip-components=1
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libcupsfilters < ports/libcupsfilters/patches/0001-no-generated-test-text-in-all.patch
patch -p1 -d src/libcupsfilters < ports/libcupsfilters/patches/0002-bannertopdf-no-open-memstream-typo.patch
patch -p1 -d src/libcupsfilters < ports/libcupsfilters/patches/0003-pdftoraster-doc-logfunc-uninitialized.patch
patch -p1 -d src/libcupsfilters < ports/libcupsfilters/patches/0004-raster-null-content-type-in-log.patch
```

**[`0001-no-generated-test-text-in-all.patch`](patches/0001-no-generated-test-text-in-all.patch)** — Do not generate the texttopdf test input as part of "make all".

> cupsfilters/test_files/test_text_lorem.txt, an input of the "make check"
> tests only, is a BUILT_SOURCES entry, so "make all" first builds
> gen-lorem-text and runs it. In a cross build that is a program of the
> target: "./gen-lorem-text: cannot execute: required file not found". Leave
> it out of BUILT_SOURCES (Makefile.am and the generated Makefile.in alike);
> the rule that makes the file stays for "make check".

Touches: `Makefile.am`, `Makefile.in` · Upstream status: Pending (any cross build)

**[`0002-bannertopdf-no-open-memstream-typo.patch`](patches/0002-bannertopdf-no-open-memstream-typo.patch)** — bannertopdf: fix the two log calls of the branch without open_memstream().

> Where open_memstream() does not exist (QNX), generate_banner_pdf() writes
> the page stream to a temporary file; the two error messages of that branch
> have a stray comma in the argument list ("...%s\n", , strerror(errno)):
> "error: expected expression before ',' token".

Touches: `cupsfilters/bannertopdf.c` · Upstream status: Pending

**[`0003-pdftoraster-doc-logfunc-uninitialized.patch`](patches/0003-pdftoraster-doc-logfunc-uninitialized.patch)** — pdftoraster: set the log function of the document structure.

> cfFilterPDFToRaster() keeps its state in a pdftoraster_doc_t on the stack.
> init_pdftoraster_doc_t() does not touch its logfunc/logdata members and
> nothing else sets them, but write_page_image() logs through them
> ("if (doc->logfunc) doc->logfunc(doc->logdata, ...)"): whatever the stack
> held is called as a function. On QNX the main thread's stack is not zero
> there, and the first such message -- "Image dimensions mismatch", which
> nearly every job produces because pdftoppm renders the whole page and the
> raster is the imageable area -- ends the filter with SIGSEGV after the
> first page header (seen on x86_64: call through a garbage pointer from
> cfFilterPDFToRaster; the same call on a new thread's zero-filled stack
> converts both pages). Use the filter data's log function.

Touches: `cupsfilters/pdftoraster.c` · Upstream status: Pending

**[`0004-raster-null-content-type-in-log.patch`](patches/0004-raster-null-content-type-in-log.patch)** — raster: do not pass a NULL content type to a "%s" of the log function.

> cfRasterPrepareHeader() logs data->content_type before it checks it for
> NULL. The CUPS filter wrapper takes it from the CONTENT_TYPE environment
> variable; cupsd always sets that, a filter started by hand (or by another
> program) may not. glibc prints "(null)"; QNX's printf dereferences the
> pointer and the filter dies with SIGSEGV in strlen() (seen with pdftops,
> pdftoraster, texttopdf, imagetopdf, imagetoraster, pwgtoraster). The call
> also lacked the "if (log)" of its neighbours.

Touches: `cupsfilters/raster.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libcupsfilters && cd build/$QNX_ARCH/libcupsfilters
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libcupsfilters/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static \
    --enable-shared \
    --disable-ghostscript \
    --disable-mutool \
    --disable-dbus \
    --disable-nls \
    --without-jpegxl \
    --with-pdftoppm-path="$PREFIX/bin/pdftoppm" \
    --with-ippfind-path="$PREFIX/bin/ippfind" \
    --with-test-font-path=/dev/null
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libcupsfilters: the filter functions of cups-filters 2 as a library -- pdftopdf (page handling), pdftoraster, texttopdf, imagetopdf/imagetoraster, rastertopdf/pwgtopdf, PCLm, bannertopdf, PPD-less driverless printing support (IPP attributes to printer capabilities), colour management and the raster helpers; with its banner/test page templates and charsets. Split out of cups-filters with 2.0; cups-filters 2 and libppd build on it. 2.2 is plain C: PDFio in place of QPDF, and Poppler's pdftoppm program in place of libpoppler (pdftoraster).
- files that cups-filters 1.x carried itself: take them over when it is still installed
- Off, as in the cups-filters 1.28 port: Ghostscript and mutool (the Poppler-based path takes their place), D-Bus colour management, NLS. Off too: JPEG XL input (new in 2.2; would add libjxl). pdftoppm, ippfind: the target's paths (configure only records the names when cross compiling).
- cupsd starts filters with a clean environment and passes no LD_* variable on (see ports/cups): DT_RPATH $PREFIX/lib, so the library finds libcups, libpdfio & co. when a filter loads it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libcupsfilters`.

### 5. What it installs

50 files under `/usr/local`: 3 shared-library entries, 12 headers.

```
/usr/local/lib/libcupsfilters.so
/usr/local/lib/libcupsfilters.so.2
/usr/local/lib/libcupsfilters.so.2.0.0
```

The complete list is `stage/<arch>/.manifest/libcupsfilters` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libcupsfilters
ls dists/8.0/*/ | grep '^libcupsfilters-'
```

This writes `libcupsfilters-<ver>-r0.tar.gz` (run time) and `libcupsfilters-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libcupsfilters
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libcupsfilters-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libcupsfilters-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libcupsfilters`](../../tests/src/) links libcupsfilters the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libcupsfilters`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libcupsfilters
/usr/local/bin/qnx-port-tests/test_libcupsfilters
```

```
== libcupsfilters ==
  ok   ...
PASS libcupsfilters
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libcupsfilters` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libcupsfilters`](../../tests/src/) -- a program linked against libcupsfilters the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - cfImageRGBToWhite: 79 128 127 255 0
   - cfImageRGBToBlack: 255 - luminance
   - cfImageRGBToCMYK: red, grey, (200,100,50), white, black
   - cfImageRGBToCMY
   - cfImageRGBToRGB: unchanged
   - cfImageCMYKToRGB: (205,195,185) and clamped (0,55,105)
   - cfImageCMYKToWhite: 198 and 28
   - cfImageWhiteToBlack: 55 255 0
   - cfImageWhiteToRGB: grey triples
   - cfImageWhiteToCMY
   - cfImageWhiteToCMYK: all in K
   - cfImageLut: inverting table
   - 4x2 RGB PNG written
   - cfImageOpen (PNG, as RGB)
   - image is 4x2
   - RGB, 3 bytes per pixel
   - cfImageGetRow: both rows, pixel for pixel
   - cfImageGetCol: last column
   - row 2 is out of range
   - cfImageCrop: 2x1 from (2,1)
   - cropped pixels (10,20,30) (200,100,50)
   - cfImageOpen (PNG, as luminance)
   - luminance rows: 79 155 20 255 / 0 128 17 127
   - cfImageOpen refuses a text file
   - cf_srgb_lut: 0, 20 ... 255, never decreasing
   - ... and 20 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcupsfilters 2.2.1-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/libcupsfilters-2.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcupsfilters 2.2.1-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/libcupsfilters-2.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcupsfilters 2.2.1-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/libcupsfilters-2.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcupsfilters 2.2.1-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/libcupsfilters-2.2.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.2.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libcupsfilters=<version>`), sources in `ported/libcupsfilters/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libcupsfilters`; port one with `scripts/port-update libcupsfilters`.

<details><summary>recipe.sh</summary>

```bash
# libcupsfilters: the filter functions of cups-filters 2 as a library --
# pdftopdf (page handling), pdftoraster, texttopdf, imagetopdf/imagetoraster,
# rastertopdf/pwgtopdf, PCLm, bannertopdf, PPD-less driverless printing
# support (IPP attributes to printer capabilities), colour management and
# the raster helpers; with its banner/test page templates and charsets.
# Split out of cups-filters with 2.0; cups-filters 2 and libppd build on it.
# 2.2 is plain C: PDFio in place of QPDF, and Poppler's pdftoppm program in
# place of libpoppler (pdftoraster).
VERSION=2.2.1
TARBALL=https://github.com/OpenPrinting/libcupsfilters/releases/download/2.2.1/libcupsfilters-2.2.1.tar.xz
SHA256=0a22b849d5068c4c86b20fbb4192d3faa3dabcc9ee844c8fd73710ed821d4860
BUILDSYS=autotools
DEPS="cups pdfio fontconfig freetype lcms2 libjpeg-turbo libpng libtiff zlib libexif"
RUNTIME_DEPS="cups poppler"
# files that cups-filters 1.x carried itself: take them over when it is still installed
REPLACES="cups-filters<2"
# Off, as in the cups-filters 1.28 port: Ghostscript and mutool (the
# Poppler-based path takes their place), D-Bus colour management, NLS.
# Off too: JPEG XL input (new in 2.2; would add libjxl).
# pdftoppm, ippfind: the target's paths (configure only records the names
# when cross compiling).
CONF_ARGS_EXTRA=( --disable-static --enable-shared --disable-ghostscript --disable-mutool
                  --disable-dbus --disable-nls --without-jpegxl
                  --with-pdftoppm-path="$PREFIX/bin/pdftoppm"
                  --with-ippfind-path="$PREFIX/bin/ippfind"
                  --with-test-font-path=/dev/null )
# cupsd starts filters with a clean environment and passes no LD_* variable
# on (see ports/cups): DT_RPATH $PREFIX/lib, so the library finds libcups,
# libpdfio & co. when a filter loads it.
LDFLAGS_APPEND="-Wl,-rpath,$PREFIX/lib -Wl,--disable-new-dtags"
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
