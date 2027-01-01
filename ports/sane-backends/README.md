# sane-backends 1.4.0

> Scanner access library (SANE API), scanner drivers, scanimage and saned

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.com/-/project/429008/uploads/843c156420e211859e974f78f64c3ea3/sane-backends-1.4.0.tar.gz |
| SHA-256 | `f99205c903dfe2fb8990f0c531232c9a00ec9c2c66ac7cb0ce50b4af9f407a72` |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | [`libusb`](../libusb/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`avahi`](../avahi/) [`curl`](../curl/) [`libxml2`](../libxml2/) [`gettext`](../gettext/) [`libiconv`](../libiconv/) [`zlib`](../zlib/) |
| Run-time dependencies | [`avahi`](../avahi/) [`curl`](../curl/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libusb`](../libusb/) [`libxml2`](../libxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sane_backends`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sane-backends` (programs, shared libraries, run-time data) and `sane-backends-dev` (headers, pkg-config/CMake files, static libraries; needs `sane-backends`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sane-backends`](https://openqnx.github.io/oss/package/x86_64/sane-backends.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sane-backends.html)) · [`sane-backends-dev`](https://openqnx.github.io/oss/package/x86_64/sane-backends-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sane-backends-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sane-backends` (dependencies come along); one version: `apk add sane-backends=<version>` | `apk del sane-backends` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sane-backends` (dependencies first) | `oss-get remove sane-backends` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sane-backends-dev` the same way, by its own name (`apk add sane-backends-dev`, `oss-get install sane-backends-dev`, by hand with its own file and list `sane-backends-dev.list`); remove it before `sane-backends`, which it needs.

```sh
# on the QNX target, as root
apk add sane-backends sane-backends-dev
apk add qnx-test-sane-backends && /usr/local/bin/qnx-port-tests/test_sane_backends    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sane-backends sane-backends-dev qnx-test-sane-backends
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sane-backends.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sane-backends.list
rm var/lib/manual/sane-backends.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sane-backends` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libusb libjpeg-turbo libpng libtiff avahi curl libxml2 gettext libiconv zlib
```

<details><summary>Full build chain (34)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`dbus`](../dbus/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libusb`](../libusb/) [`libwebp`](../libwebp/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://gitlab.com/-/project/429008/uploads/843c156420e211859e974f78f64c3ea3/sane-backends-1.4.0.tar.gz
mkdir -p dist src/sane-backends
curl -fL -o dist/$(basename $URL) $URL
echo "f99205c903dfe2fb8990f0c531232c9a00ec9c2c66ac7cb0ce50b4af9f407a72  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/sane-backends --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sane-backends < ports/sane-backends/patches/0001-qnx-min-max-macros.patch
patch -p1 -d src/sane-backends < ports/sane-backends/patches/0002-qnx-umax-pp-xopen-source.patch
patch -p1 -d src/sane-backends < ports/sane-backends/patches/0003-net-without-avahi.patch
```

**[`0001-qnx-min-max-macros.patch`](patches/0001-qnx-min-max-macros.patch)** — Undefine QNX's min() and max() macros before functions of those names.

> QNX's <stdlib.h> defines min(a,b) and max(a,b) as macros for C programs
> (with _QNX_SOURCE, which this build needs for the rest of the API). The
> ricoh2 and sm3840 drivers define static functions called min and max:
> the macro expands inside the function's own declaration and the compiler
> stops with "expected ')' before 'v1'". Drop the macros where the functions
> are defined; the calls then reach the functions, as on other systems.

Touches: `backend/ricoh2_buffer.c`, `backend/sm3840.c`, `backend/sm3840_lib.c` · Upstream status: QNX-specific

**[`0002-qnx-umax-pp-xopen-source.patch`](patches/0002-qnx-umax-pp-xopen-source.patch)** — umax_pp tool: do not define an empty _XOPEN_SOURCE on QNX.

> tools/umax_pp.c starts with "#define _XOPEN_SOURCE" (no value). QNX's
> <sys/platform.h> accepts only the values 500, 600 and 700 and stops with
> "#error This version of XOPEN_SOURCE is not supported" for anything else.
> The build already asks for the full API with _QNX_SOURCE, so the define
> is simply left out there.

Touches: `tools/umax_pp.c` · Upstream status: QNX-specific

**[`0003-net-without-avahi.patch`](patches/0003-net-without-avahi.patch)** — net: do not lock the Avahi thread when there is none

> Without a D-Bus system bus net_avahi_init() gives up ("Avahi init failed,
> support disabled") and leaves avahi_thread NULL, but sane_init() and
> sane_open() went on to lock it: libavahi-common's assertion ended every
> program that uses the net driver.

Touches: `backend/net.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/sane-backends; B=build/$QNX_ARCH/sane-backends; mkdir -p $B
```

```bash
do_build() { make -C "$B" -j"$(nproc)" -k; }
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/var/lock/sane" && : > "$STAGE$PREFIX/var/lock/sane/.keep"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- SANE backends: the scanner access library libsane (the SANE API, <sane/sane.h>) with its loadable scanner drivers (lib/sane/libsane-*.so: USB flatbed, sheet-fed and multifunction scanners, the eSCL/AirScan network driver, the net driver for a remote saned, and the test driver that produces known pictures without hardware), scanimage (command-line scanning to PNM, TIFF, PNG, JPEG and PDF), sane-find-scanner, sane-config and saned (the network scanning daemon).
- libusb: how every USB scanner is reached. libjpeg-turbo, libpng, libtiff: scanimage's output formats and the drivers of scanners that deliver JPEG. avahi, curl, libxml2: the escl driver (finds network scanners with mDNS, talks HTTP, parses XML capabilities). gettext: translated option names.
- The driver configuration is in etc/sane.d, lock files in var/lock/sane. --enable-pthread: scanners' reader tasks are threads, not forked processes. Left out: v4l and gphoto2 (cameras; no libv4l, no libgphoto2), SNMP discovery (no net-snmp), systemd socket activation, PDF from eSCL scanners through poppler. SCSI and parallel-port scanners have no transport on QNX: their drivers build on the stub SCSI layer and report no devices. configure decides whether mmap() works by running a program, which a cross build cannot do, and then assumes it does not; the pieusb driver refuses to build without it. QNX's mmap() maps files MAP_SHARED and MAP_PRIVATE.
- -k: some 90 drivers are compiled; when one does not build, make goes on so that the log names every file that fails, and still ends with an error.
- The drivers' lock files go to var/lock/sane; packages leave out empty directories.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sane-backends`.

### 5. What it installs

487 files under `/usr/local`: 2 shared-library entries, 6 programs, 2 headers.

```
/usr/local/lib/libsane.so
/usr/local/lib/libsane.so.1
/usr/local/bin/gamma4scanimage
/usr/local/bin/sane-config
/usr/local/bin/sane-find-scanner
/usr/local/bin/scanimage
/usr/local/bin/umax_pp
/usr/local/sbin/saned
```

The complete list is `stage/<arch>/.manifest/sane-backends` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sane-backends
ls dists/8.0/*/ | grep '^sane-backends-'
```

This writes `sane-backends-<ver>-r0.tar.gz` (run time) and `sane-backends-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sane-backends
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sane-backends-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sane-backends-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sane_backends`](../../tests/src/) links sane-backends the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sane-backends`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sane-backends
/usr/local/bin/qnx-port-tests/test_sane_backends
```

```
== sane-backends ==
  ok   ...
PASS sane-backends
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sane_backends` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sane_backends`](../../tests/src/) -- a program linked against sane-backends the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - scanimage -V: …
   - sane-config --version: …
   - sane-config --libs names -lsane
   - drivers installed: test, net, escl
   - … drivers in lib/sane
   - etc/sane.d/dll.conf and test.conf installed
   - sane-find-scanner -q runs to the end
   - scanimage -L lists test:0 and test:1
   - option --… offered
   - gray scan: PGM …x…, maxval 255
   - 20 x 10 mm at 100 dpi -> …x… pixels
   - Solid black: all …) pixels are 0
   - colour scan: PPM …x…
   - Solid white: all …) samples are 255
   - 200 dpi: width … (twice …)
   - 16-bit gray: maxval 65535, two bytes per pixel
   - 1-bit scan is a PBM (P4)
   - Grid picture has black and white pixels
   - TIFF output has a TIFF signature
   - PNG output has a PNG signature
   - JPEG output has a JPEG signature
   - -o o.png picks the format from the file name
   - an unknown device is refused: …
   - an invalid option value is refused
   - net driver finds net:127.0.0.1:test:0 through saned
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-backends 1.4.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/sane-backends-1.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-backends 1.4.0-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/sane-backends-1.4.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-backends 1.4.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/sane-backends-1.4.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-backends 1.4.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/sane-backends-1.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-backends 1.4.0-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/sane-backends-1.4.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-backends 1.4.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/sane-backends-1.4.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.4.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sane-backends=<version>`), sources in `ported/sane-backends/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sane-backends`; port one with `scripts/port-update sane-backends`.

<details><summary>recipe.sh</summary>

```bash
# SANE backends: the scanner access library libsane (the SANE API,
# <sane/sane.h>) with its loadable scanner drivers (lib/sane/libsane-*.so:
# USB flatbed, sheet-fed and multifunction scanners, the eSCL/AirScan
# network driver, the net driver for a remote saned, and the test driver
# that produces known pictures without hardware), scanimage (command-line
# scanning to PNM, TIFF, PNG, JPEG and PDF), sane-find-scanner, sane-config
# and saned (the network scanning daemon).
VERSION=1.4.0
TARBALL=https://gitlab.com/-/project/429008/uploads/843c156420e211859e974f78f64c3ea3/sane-backends-1.4.0.tar.gz
SHA256=f99205c903dfe2fb8990f0c531232c9a00ec9c2c66ac7cb0ce50b4af9f407a72
BUILDSYS=autotools
# libusb: how every USB scanner is reached. libjpeg-turbo, libpng, libtiff:
# scanimage's output formats and the drivers of scanners that deliver JPEG.
# avahi, curl, libxml2: the escl driver (finds network scanners with mDNS,
# talks HTTP, parses XML capabilities). gettext: translated option names.
DEPS="libusb libjpeg-turbo libpng libtiff avahi curl libxml2 gettext libiconv zlib"
# The driver configuration is in etc/sane.d, lock files in var/lock/sane.
# --enable-pthread: scanners' reader tasks are threads, not forked processes.
# Left out: v4l and gphoto2 (cameras; no libv4l, no libgphoto2), SNMP
# discovery (no net-snmp), systemd socket activation, PDF from eSCL scanners
# through poppler. SCSI and parallel-port scanners have no transport on QNX:
# their drivers build on the stub SCSI layer and report no devices.
# configure decides whether mmap() works by running a program, which a cross
# build cannot do, and then assumes it does not; the pieusb driver refuses
# to build without it. QNX's mmap() maps files MAP_SHARED and MAP_PRIVATE.
CONF_ENV=( ac_cv_func_mmap_fixed_mapped=yes )
CONF_ARGS_EXTRA=(
  --sysconfdir="$PREFIX/etc" --localstatedir="$PREFIX/var"
  --enable-pthread --disable-rpath
  --with-usb --with-avahi --with-libcurl
  --without-v4l --without-gphoto2 --without-snmp --without-systemd --without-poppler-glib
)
# -k: some 90 drivers are compiled; when one does not build, make goes on so
# that the log names every file that fails, and still ends with an error.
do_build() { make -C "$B" -j"$(nproc)" -k; }
# The drivers' lock files go to var/lock/sane; packages leave out empty directories.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/var/lock/sane" && : > "$STAGE$PREFIX/var/lock/sane/.keep"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
