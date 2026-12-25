# cups-filters 2.0.1

> OpenPrinting CUPS filters

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/OpenPrinting/cups-filters/releases/download/2.0.1/cups-filters-2.0.1.tar.xz |
| SHA-256 | `39e71de3ce06762b342749f1dc7cba6817738f7bf4d322c1bb9ab10b8569ab80` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`cups`](../cups/) [`libcupsfilters`](../libcupsfilters/) [`libppd`](../libppd/) |
| Run-time dependencies | [`avahi`](../avahi/) [`cups`](../cups/) [`libcupsfilters`](../libcupsfilters/) [`libiconv`](../libiconv/) [`libppd`](../libppd/) [`libxcrypt`](../libxcrypt/) [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cups_filters`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cups-filters` (programs, shared libraries, run-time data) and `cups-filters-dev` (headers, pkg-config/CMake files, static libraries; needs `cups-filters`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cups-filters`](https://openqnx.github.io/oss/package/x86_64/cups-filters.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cups-filters.html)) · [`cups-filters-dev`](https://openqnx.github.io/oss/package/x86_64/cups-filters-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cups-filters-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cups-filters` (dependencies come along); one version: `apk add cups-filters=<version>` | `apk del cups-filters` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cups-filters` (dependencies first) | `oss-get remove cups-filters` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cups-filters-dev` the same way, by its own name (`apk add cups-filters-dev`, `oss-get install cups-filters-dev`, by hand with its own file and list `cups-filters-dev.list`); remove it before `cups-filters`, which it needs.

```sh
# on the QNX target, as root
apk add cups-filters cups-filters-dev
apk add qnx-test-cups-filters && /usr/local/bin/qnx-port-tests/test_cups_filters    # its on-target test, from tests-8.0.6-<arch>
apk del cups-filters cups-filters-dev qnx-test-cups-filters
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cups-filters.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cups-filters.list
rm var/lib/manual/cups-filters.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cups-filters` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (36 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild cups libcupsfilters libppd
```

<details><summary>Full build chain (36)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cups`](../cups/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`lcms2`](../lcms2/) [`libcupsfilters`](../libcupsfilters/) [`libdaemon`](../libdaemon/) [`libexif`](../libexif/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libppd`](../libppd/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`pdfio`](../pdfio/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/OpenPrinting/cups-filters/releases/download/2.0.1/cups-filters-2.0.1.tar.xz
mkdir -p dist src/cups-filters
curl -fL -o dist/$(basename $URL) $URL
echo "39e71de3ce06762b342749f1dc7cba6817738f7bf4d322c1bb9ab10b8569ab80  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/cups-filters --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/cups-filters < ports/cups-filters/patches/0001-link-libppd-before-libcups.patch
```

**[`0001-link-libppd-before-libcups.patch`](patches/0001-link-libppd-before-libcups.patch)** — Link libppd (and libcupsfilters) before libcups in every filter.

> libppd 2 carries the PPD API that CUPS 2.x still has in libcups, under the
> same names (ppdOpenFile, ppdClose, ppdMarkDefaults, ... 40 functions) but
> with its own ppd_file_t. Sixteen programs list $(CUPS_LIBS) first. Linux
> distributions link with --as-needed, which drops libcups from those
> programs' own DT_NEEDED, so libppd's functions are found first; without it
> (QNX build) libcups comes first in the lookup order and libppd's own calls
> bind to libcups: ppdFilterFreePPDFile() -> libcups's ppdClose() on a libppd
> structure -> SIGSEGV in cupsArrayDelete() at the end of every job that has
> a PPD (seen with pwgtopdf and imagetopdf; LD_PRELOAD=libppd.so.2 makes both
> work). Put $(CUPS_LIBS) last, as the other filters already have it
> (Makefile.am and the generated Makefile.in alike).

Touches: `Makefile.am`, `Makefile.in` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/cups-filters && cd build/$QNX_ARCH/cups-filters
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/cups-filters/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static \
    --disable-ghostscript \
    --disable-mutool \
    --disable-foomatic \
    --disable-nls \
    --enable-poppler \
    --enable-driverless \
    --disable-universal-cups-filter \
    --enable-individual-cups-filters \
    --with-ippfind-path="$PREFIX/bin/ippfind" \
    --with-cups-config="$STAGE$PREFIX/bin/cups-config" \
    --with-fontdir="$PREFIX/share/fonts"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cups-filters: the CUPS filters for everything but macOS -- PDF as the print job format: pdftopdf (page handling), pdftoraster and pdftops (Poppler's programs), texttopdf (fontconfig), imagetopdf/imagetoraster, pwgtopdf, rastertopclx, the PWG/Apple raster and PCLm filters and driverless (PPDs for IPP Everywhere printers). From 2.0 on this is only the filter programs, their MIME rules and the driverless utilities: the filter functions are libcupsfilters, PPD support is libppd, and cups-browsed is a component of its own (ports/cups-browsed).
- Off, as before: Ghostscript and MuPDF filters (the Poppler-based pdftops and pdftoraster take their place), Foomatic, NLS. One program per filter with its own MIME conversion rule, as 1.28 had them (cupsd chains them); upstream's new default, the single "universal" filter program with its own MIME rules, is not built. cups-config: the staged one (it names the target paths: the filters go to CUPS's server directory, $PREFIX/lib/cups/filter).
- cupsd starts filters with a clean environment and passes no LD_* variable on (see ports/cups): DT_RPATH $PREFIX/lib so the filters find libcups, libcupsfilters, libppd. -z stack-size: 8 MiB main stack like ports/cups (QNX's default main-thread stack is small).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cups-filters`.

### 5. What it installs

51 files under `/usr/local`, 2 programs.

```
/usr/local/bin/driverless
/usr/local/bin/driverless-fax
```

The complete list is `stage/<arch>/.manifest/cups-filters` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cups-filters
ls dists/8.0/*/ | grep '^cups-filters-'
```

This writes `cups-filters-<ver>-r0.tar.gz` (run time) and `cups-filters-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cups-filters
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cups-filters-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cups-filters-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cups_filters`](../../tests/src/) links cups-filters the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cups-filters`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cups-filters
/usr/local/bin/qnx-port-tests/test_cups_filters
```

```
== cups-filters ==
  ok   ...
PASS cups-filters
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cups_filters` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cups_filters`](../../tests/src/) -- a program linked against cups-filters the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - 2-page input PDF (qpdf rebuilt its xref)
   - pdftopdf: 2 pages through
   - pdftopdf page-ranges=2: only \
   - pdftopdf number-up=2: both pages on one sheet
   - pdftops: PostScript, %%Pages: 2
   - texttopdf: a 1-page PDF with an embedded TrueType font (…)
   - texttopdf without CONTENT_TYPE: still a 1-page PDF
   - imagetopdf: PNG image to a 1-page PDF
   - pdftoraster without a PPD: CUPS raster (…), 2 pages
   - driverless: PPD generated from the IPP printer's attributes
   - PPD: the printer's make, QNXTest
   - PPD: cupsFilter2 image/pwg-raster (the printer's only format)
   - PPD: page sizes
   - pdftoraster: PWG raster (…)
   - pwgtopdf: the raster back to a 2-page PDF
   - imagetopdf with the PPD: a 1-page PDF, clean exit

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | cups-filters 1.28.17-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/cups-filters-1.28.17-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-1.28.17-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-1.28.17-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-1.28.17-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r3 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-1.28.17-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r4 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-1.28.17-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r6 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-1.28.17-r6.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r7 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-1.28.17-r7.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 2.0.1-r0 | ❌ FAIL | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-2.0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 2.0.1-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/cups-filters-2.0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | cups-filters 1.28.17-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/cups-filters-1.28.17-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-1.28.17-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-1.28.17-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-1.28.17-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r3 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-1.28.17-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r4 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-1.28.17-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r6 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-1.28.17-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 1.28.17-r7 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-1.28.17-r7.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 2.0.1-r0 | ❌ FAIL | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-2.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cups-filters 2.0.1-r1 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/cups-filters-2.0.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.1**. Kept from earlier: `1.28.17` ([recipe and patches](versions/1.28.17/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cups-filters=<version>`), sources in `ported/cups-filters/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cups-filters`; port one with `scripts/port-update cups-filters`.

<details><summary>recipe.sh</summary>

```bash
# cups-filters: the CUPS filters for everything but macOS -- PDF as the
# print job format: pdftopdf (page handling), pdftoraster and pdftops
# (Poppler's programs), texttopdf (fontconfig), imagetopdf/imagetoraster,
# pwgtopdf, rastertopclx, the PWG/Apple raster and PCLm filters and
# driverless (PPDs for IPP Everywhere printers).
# From 2.0 on this is only the filter programs, their MIME rules and the
# driverless utilities: the filter functions are libcupsfilters, PPD support
# is libppd, and cups-browsed is a component of its own (ports/cups-browsed).
VERSION=2.0.1
TARBALL=https://github.com/OpenPrinting/cups-filters/releases/download/2.0.1/cups-filters-2.0.1.tar.xz
SHA256=39e71de3ce06762b342749f1dc7cba6817738f7bf4d322c1bb9ab10b8569ab80
BUILDSYS=autotools
DEPS="cups libcupsfilters libppd"
RUNTIME_DEPS="cups poppler"
# Off, as before: Ghostscript and MuPDF filters (the Poppler-based pdftops
# and pdftoraster take their place), Foomatic, NLS.
# One program per filter with its own MIME conversion rule, as 1.28 had
# them (cupsd chains them); upstream's new default, the single "universal"
# filter program with its own MIME rules, is not built.
# cups-config: the staged one (it names the target paths: the filters go
# to CUPS's server directory, $PREFIX/lib/cups/filter).
CONF_ARGS_EXTRA=( --disable-static --disable-ghostscript --disable-mutool
                  --disable-foomatic --disable-nls --enable-poppler --enable-driverless
                  --disable-universal-cups-filter --enable-individual-cups-filters
                  --with-ippfind-path="$PREFIX/bin/ippfind"
                  --with-cups-config="$STAGE$PREFIX/bin/cups-config"
                  --with-fontdir="$PREFIX/share/fonts" )
# cupsd starts filters with a clean environment and passes no LD_* variable
# on (see ports/cups): DT_RPATH $PREFIX/lib so the filters find libcups,
# libcupsfilters, libppd. -z stack-size: 8 MiB main stack like ports/cups
# (QNX's default main-thread stack is small).
LDFLAGS_APPEND="-Wl,-rpath,$PREFIX/lib -Wl,--disable-new-dtags -Wl,-z,stack-size=8388608 -Wl,-z,noexecstack"
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
