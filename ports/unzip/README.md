# unzip 6.0

> Info-ZIP UnZip: lists, tests and extracts .zip archives (unzip, zipinfo, funzip, unzipsfx, zipgrep)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://downloads.sourceforge.net/infozip/unzip60.tar.gz |
| SHA-256 | `036d96991646d0449ed0aa952e4fbe21b476ce994abc276e49d30e686708bd37` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_unzip`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `unzip` (programs, shared libraries, run-time data) and `unzip-dev` (headers, pkg-config/CMake files, static libraries; needs `unzip`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`unzip`](https://openqnx.github.io/oss/package/x86_64/unzip.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/unzip.html)) · [`unzip-dev`](https://openqnx.github.io/oss/package/x86_64/unzip-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/unzip-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add unzip` (dependencies come along); one version: `apk add unzip=<version>` | `apk del unzip` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install unzip` (dependencies first) | `oss-get remove unzip` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`unzip-dev` the same way, by its own name (`apk add unzip-dev`, `oss-get install unzip-dev`, by hand with its own file and list `unzip-dev.list`); remove it before `unzip`, which it needs.

```sh
# on the QNX target, as root
apk add unzip unzip-dev
apk add qnx-test-unzip && /usr/local/bin/qnx-port-tests/test_unzip    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del unzip unzip-dev qnx-test-unzip
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/unzip.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/unzip.list
rm var/lib/manual/unzip.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild unzip` performs exactly the same steps (2–5) in one command.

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
URL=https://downloads.sourceforge.net/infozip/unzip60.tar.gz
mkdir -p dist src/unzip
curl -fL -o dist/$(basename $URL) $URL
echo "036d96991646d0449ed0aa952e4fbe21b476ce994abc276e49d30e686708bd37  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/unzip --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/unzip < ports/unzip/patches/0001-fixes-from-debian-6.0-32.patch
```

**[`0001-fixes-from-debian-6.0-32.patch`](patches/0001-fixes-from-debian-6.0-32.patch)** — Security and correctness fixes for UnZip 6.0, as carried by Debian (unzip 6.0-32).

> UnZip 6.0 (2009) is the last Info-ZIP release; the fixes made since are
> carried by the distributions. This is Debian's patch series as one patch,
> without the two Debian-only changes (version banner, man page section):
>
> CVE-2014-8139, CVE-2014-8140, CVE-2014-8141, CVE-2014-9636, CVE-2014-9913,
> CVE-2015-7696, CVE-2015-7697, CVE-2016-9844, CVE-2018-1000035,
> CVE-2019-13232 (zip bomb with overlapped entries, by Mark Adler),
> CVE-2022-0529, CVE-2022-0530, the three overflow fixes of 2026 that the
> Debian changelog lists as CAN-2026-2034440, -2034442 and -2034443, a
> hardened parser for the Unicode path extra field, an integer underflow with
> encrypted entries; and the PKWARE verification bit, 32-bit UID/GID extra
> fields, the symlink flag, larger compression-factor and host-version
> fields, Unix timestamps restored accurately, messages for big files,
> Zip64 archives written on Windows, zipgrep fixes, no build date in the
> banner, a newline when interrupted.

Touches: `crypt.c`, `extract.c`, `fileio.c`, `globals.c`, `globals.h`, `inflate.c` … · Upstream status: Inappropriate (upstream inactive; from Debian unzip 6.0-32)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/unzip; B=build/$QNX_ARCH/unzip; mkdir -p $B
```

```bash
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  make -C "$B" -f unix/Makefile generic CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
    LD="qcc -V$QCC_TARGET" IZ_BZIP2=/nonexistent LOCAL_UNZIP="-O2 $UNZIP_DEFS"
}
```

```bash
do_install() {
  make -C "$B" -f unix/Makefile install prefix="$STAGE$PREFIX" MANDIR="$STAGE$PREFIX/share/man/man1"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Info-ZIP UnZip 6.0: lists, tests and extracts .zip archives (unzip, zipinfo, funzip, unzipsfx, zipgrep). The last Info-ZIP release, and the counterpart of the zip component.
- 0001: the security and correctness fixes made since 2009, as Debian carries them. unix/Makefile "generic": unix/configure probes the compiler (compile and link tests only) and writes the flags; it builds in the source tree, so in a copy (src/ stays clean for scripts/mkpatch). Options as the distributions build it: large files and Zip64, UTF-8 names, no bzip2 method. zipgrep is a POSIX sh script.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH unzip`.

### 5. What it installs

10 files under `/usr/local`, 5 programs.

```
/usr/local/bin/funzip
/usr/local/bin/unzip
/usr/local/bin/unzipsfx
/usr/local/bin/zipgrep
/usr/local/bin/zipinfo
```

The complete list is `stage/<arch>/.manifest/unzip` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa unzip
ls dists/8.0/*/ | grep '^unzip-'
```

This writes `unzip-<ver>-r0.tar.gz` (run time) and `unzip-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add unzip
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/unzip-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/unzip-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_unzip`](../../tests/src/) links unzip the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-unzip`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-unzip
/usr/local/bin/qnx-port-tests/test_unzip
```

```
== unzip ==
  ok   ...
PASS unzip
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_unzip` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_unzip`](../../tests/src/) -- a program linked against unzip the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -t: all members pass their CRC
   - -d: extracts into a directory, with the sub-directory
   - -x excludes a member
   - -j junks the paths
   - a damaged member is detected

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | unzip 6.0-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/aarch64le/unzip-6.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | unzip 6.0-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/x86_64/unzip-6.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add unzip=<version>`), sources in `ported/unzip/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates unzip`; port one with `scripts/port-update unzip`.

<details><summary>recipe.sh</summary>

```bash
# Info-ZIP UnZip 6.0: lists, tests and extracts .zip archives (unzip,
# zipinfo, funzip, unzipsfx, zipgrep). The last Info-ZIP release, and the
# counterpart of the zip component.
VERSION=6.0
TARBALL=https://downloads.sourceforge.net/infozip/unzip60.tar.gz
SHA256=036d96991646d0449ed0aa952e4fbe21b476ce994abc276e49d30e686708bd37
DEPS=""
# 0001: the security and correctness fixes made since 2009, as Debian
# carries them.
# unix/Makefile "generic": unix/configure probes the compiler (compile and
# link tests only) and writes the flags; it builds in the source tree, so
# in a copy (src/ stays clean for scripts/mkpatch). Options as the
# distributions build it: large files and Zip64, UTF-8 names, no bzip2
# method. zipgrep is a POSIX sh script.
BUILDSYS=custom
UNZIP_DEFS="-DLARGE_FILE_SUPPORT -DZIP64_SUPPORT -DUNICODE_SUPPORT -DUNICODE_WCHAR -DUTF8_MAYBE_NATIVE -DNO_LCHMOD -DDATE_FORMAT=DF_YMD -DACORN_FTYPE_NFS -DWILD_STOP_AT_DIR -DNOMEMCPY"
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  make -C "$B" -f unix/Makefile generic CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
    LD="qcc -V$QCC_TARGET" IZ_BZIP2=/nonexistent LOCAL_UNZIP="-O2 $UNZIP_DEFS"
}
do_install() {
  make -C "$B" -f unix/Makefile install prefix="$STAGE$PREFIX" MANDIR="$STAGE$PREFIX/share/man/man1"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
