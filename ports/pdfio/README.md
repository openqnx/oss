# pdfio 1.6.7

> PDF read/write library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/michaelrsweet/pdfio/releases/download/v1.6.7/pdfio-1.6.7.tar.gz |
| SHA-256 | `4ca478ed8399ec0176b7cb849fd9c368305f357a985d44301d669170496e432a` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`zlib`](../zlib/) [`libpng`](../libpng/) |
| Run-time dependencies | [`libpng`](../libpng/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_pdfio`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `pdfio` (programs, shared libraries, run-time data) and `pdfio-dev` (headers, pkg-config/CMake files, static libraries; needs `pdfio`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`pdfio`](https://openqnx.github.io/oss/package/x86_64/pdfio.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pdfio.html)) · [`pdfio-dev`](https://openqnx.github.io/oss/package/x86_64/pdfio-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pdfio-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add pdfio` (dependencies come along); one version: `apk add pdfio=<version>` | `apk del pdfio` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install pdfio` (dependencies first) | `oss-get remove pdfio` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`pdfio-dev` the same way, by its own name (`apk add pdfio-dev`, `oss-get install pdfio-dev`, by hand with its own file and list `pdfio-dev.list`); remove it before `pdfio`, which it needs.

```sh
# on the QNX target, as root
apk add pdfio pdfio-dev
apk add qnx-test-pdfio && /usr/local/bin/qnx-port-tests/test_pdfio    # its on-target test, from tests-8.0.6-<arch>-p
apk del pdfio pdfio-dev qnx-test-pdfio
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/pdfio.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/pdfio.list
rm var/lib/manual/pdfio.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild pdfio` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zlib libpng
```

### 2. Get the upstream source

```bash
URL=https://github.com/michaelrsweet/pdfio/releases/download/v1.6.7/pdfio-1.6.7.tar.gz
mkdir -p dist src/pdfio
curl -fL -o dist/$(basename $URL) $URL
echo "4ca478ed8399ec0176b7cb849fd9c368305f357a985d44301d669170496e432a  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/pdfio --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/pdfio; B=build/$QNX_ARCH/pdfio; mkdir -p $B
```

```bash
do_configure() {
  cp -a "$S/." "$B/" && cd "$B" && \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
  CFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" --enable-shared --disable-static --enable-libpng
}
```

```bash
do_build() { make -C "$B" -j"$(nproc)" libpdfio.so.1; }
```

```bash
do_install() {
  local d="$STAGE$PREFIX"
  mkdir -p "$d/lib/pkgconfig" "$d/include" "$d/share/man/man3" && \
  install -m 755 "$B/libpdfio.so.1" "$d/lib/" && ln -sf libpdfio.so.1 "$d/lib/libpdfio.so" && \
  install -m 644 "$B/pdfio.h" "$B/pdfio-content.h" "$d/include/" && \
  install -m 644 "$B/pdfio.pc" "$d/lib/pkgconfig/" && \
  install -m 644 "$B/doc/pdfio.3" "$d/share/man/man3/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- PDFio: a small C library for reading and writing PDF files (objects, streams, pages, content, encryption), by the author of CUPS. Here for libcupsfilters 2.2, which does its PDF work with it (>= 1.6.4).
- PDFio's configure writes one Makefile for a build in the source tree (no VPATH), so configure and build in a copy of it, with the compiler settings the autotools driver uses. Shared library only (libpdfio.so.1); PNG images through libpng.
- The library only: "all" also links the test programs.
- The install target depends on "all" (the test programs) and installs the example sources and the HTML manual: copy what a library package needs.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH pdfio`.

### 5. What it installs

6 files under `/usr/local`: 2 shared-library entries, 2 headers.

```
/usr/local/lib/libpdfio.so
/usr/local/lib/libpdfio.so.1
```

The complete list is `stage/<arch>/.manifest/pdfio` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa pdfio
ls dists/8.0/*/ | grep '^pdfio-'
```

This writes `pdfio-<ver>-r0.tar.gz` (run time) and `pdfio-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add pdfio
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/pdfio-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/pdfio-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_pdfio`](../../tests/src/) links pdfio the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-pdfio`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-pdfio
/usr/local/bin/qnx-port-tests/test_pdfio
```

```
== pdfio ==
  ok   ...
PASS pdfio
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_pdfio` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_pdfio`](../../tests/src/) -- a program linked against pdfio the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - header: PDFIO_VERSION 1.6.7
   - pdfioFileCreate (PDF 1.7, 612x792 MediaBox)
   - base font object (Helvetica)
   - page 1: content stream written with pdfioStreamPuts
   - page 2: drawn with pdfioContentText*
   - an object with a dictionary and an array
   - 2 pages while writing
   - pdfioFileClose writes the file
   - no error reported while writing
   - file: %PDF-1.7 ... %%EOF
   - pdfioFileOpen
   - version 1.7
   - 2 pages
   - title
   - author
   - subject
   - keywords
   - creator
   - creation date 2023-11-14T22:13:20Z (written as a PDF date, parsed back)
   - catalog dictionary /Type /Catalog
   - page 1 is a /Page object
   - page 1 MediaBox [0 0 612 792]
   - page 1 has one content stream
   - page 1 stream decodes to the bytes written
   - page 2
   - ... and 21 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pdfio 1.6.7-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/pdfio-1.6.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pdfio 1.6.7-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/pdfio-1.6.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pdfio 1.6.7-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/pdfio-1.6.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pdfio 1.6.7-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/pdfio-1.6.7-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.6.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add pdfio=<version>`), sources in `ported/pdfio/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates pdfio`; port one with `scripts/port-update pdfio`.

<details><summary>recipe.sh</summary>

```bash
# PDFio: a small C library for reading and writing PDF files (objects,
# streams, pages, content, encryption), by the author of CUPS. Here for
# libcupsfilters 2.2, which does its PDF work with it (>= 1.6.4).
VERSION=1.6.7
TARBALL=https://github.com/michaelrsweet/pdfio/releases/download/v1.6.7/pdfio-1.6.7.tar.gz
SHA256=4ca478ed8399ec0176b7cb849fd9c368305f357a985d44301d669170496e432a
DEPS="zlib libpng"
BUILDSYS=custom
# PDFio's configure writes one Makefile for a build in the source tree (no
# VPATH), so configure and build in a copy of it, with the compiler settings
# the autotools driver uses. Shared library only (libpdfio.so.1); PNG images
# through libpng.
do_configure() {
  cp -a "$S/." "$B/" && cd "$B" && \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
  CFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" --enable-shared --disable-static --enable-libpng
}
# The library only: "all" also links the test programs.
do_build() { make -C "$B" -j"$(nproc)" libpdfio.so.1; }
# The install target depends on "all" (the test programs) and installs the
# example sources and the HTML manual: copy what a library package needs.
do_install() {
  local d="$STAGE$PREFIX"
  mkdir -p "$d/lib/pkgconfig" "$d/include" "$d/share/man/man3" && \
  install -m 755 "$B/libpdfio.so.1" "$d/lib/" && ln -sf libpdfio.so.1 "$d/lib/libpdfio.so" && \
  install -m 644 "$B/pdfio.h" "$B/pdfio-content.h" "$d/include/" && \
  install -m 644 "$B/pdfio.pc" "$d/lib/pkgconfig/" && \
  install -m 644 "$B/doc/pdfio.3" "$d/share/man/man3/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
