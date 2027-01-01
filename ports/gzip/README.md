# gzip 1.15

> GNU gzip: gzip, gunzip, zcat and the z* helper scripts

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/gzip/gzip-1.15.tar.xz |
| SHA-256 | `9aa0cc780dec156b8282844833b342ab7cb08c25d2cd9a1869cdd0df31deff48` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gzip`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gzip` (programs, shared libraries, run-time data) and `gzip-dev` (headers, pkg-config/CMake files, static libraries; needs `gzip`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gzip`](https://openqnx.github.io/oss/package/x86_64/gzip.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gzip.html)) · [`gzip-dev`](https://openqnx.github.io/oss/package/x86_64/gzip-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gzip-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gzip` (dependencies come along); one version: `apk add gzip=<version>` | `apk del gzip` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gzip` (dependencies first) | `oss-get remove gzip` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gzip-dev` the same way, by its own name (`apk add gzip-dev`, `oss-get install gzip-dev`, by hand with its own file and list `gzip-dev.list`); remove it before `gzip`, which it needs.

```sh
# on the QNX target, as root
apk add gzip gzip-dev
apk add qnx-test-gzip && /usr/local/bin/qnx-port-tests/test_gzip    # its on-target test, from tests-8.0.6-<arch>-g
apk del gzip gzip-dev qnx-test-gzip
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gzip.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gzip.list
rm var/lib/manual/gzip.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gzip` performs exactly the same steps (2–5) in one command.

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
URL=https://ftp.gnu.org/gnu/gzip/gzip-1.15.tar.xz
mkdir -p dist src/gzip
curl -fL -o dist/$(basename $URL) $URL
echo "9aa0cc780dec156b8282844833b342ab7cb08c25d2cd9a1869cdd0df31deff48  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gzip --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gzip; B=build/$QNX_ARCH/gzip; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  local f
  for f in gunzip gzexe uncompress zcat zcmp zdiff zegrep zfgrep zforce zgrep zless zmore znew; do
    sed -i '1s|^#!.*|#!/bin/sh|' "$STAGE$PREFIX/bin/$f" || return 1
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU gzip. The SDP has its own gzip; this one installs in /usr/local/bin with the helper scripts (zgrep, zdiff, zless, zmore, ...).
- gunzip, zcat, zgrep and the other helpers are installed as #!/bin/bash scripts (configure's SHELL); a QNX target has no /bin/bash. They are POSIX sh scripts: run them with /bin/sh (hazard 105).
- zgrep and the other helpers call the grep that configure found on the build host by its full path (/usr/bin/grep); a target has it elsewhere. Let them find grep in PATH.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gzip`.

### 5. What it installs

26 files under `/usr/local`, 14 programs.

```
/usr/local/bin/gunzip
/usr/local/bin/gzexe
/usr/local/bin/gzip
/usr/local/bin/uncompress
/usr/local/bin/zcat
/usr/local/bin/zcmp
/usr/local/bin/zdiff
/usr/local/bin/zegrep
/usr/local/bin/zfgrep
/usr/local/bin/zforce
/usr/local/bin/zgrep
/usr/local/bin/zless
/usr/local/bin/zmore
/usr/local/bin/znew
```

The complete list is `stage/<arch>/.manifest/gzip` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gzip
ls dists/8.0/*/ | grep '^gzip-'
```

This writes `gzip-<ver>-r0.tar.gz` (run time) and `gzip-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gzip
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gzip-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gzip-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gzip`](../../tests/src/) links gzip the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gzip`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gzip
/usr/local/bin/qnx-port-tests/test_gzip
```

```
== gzip ==
  ok   ...
PASS gzip
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gzip` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gzip`](../../tests/src/) -- a program linked against gzip the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - gzip replaces the file with .gz
   - compressed to under a fifth (… -> … bytes)
   - -t: the file is intact
   - -d gives the original back
   - -k keeps the input; -9 (…) is not larger than -1 (…)
   - -dc to stdout
   - zcat
   - gunzip
   - -S sets the suffix
   - zdiff: compressed and plain file are equal
   - a truncated file is detected
   - a damaged file is detected

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gzip 1.15-r1 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/aarch64le/gzip-1.15-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gzip 1.15-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/gzip-1.15-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gzip 1.15-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gzip-1.15-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gzip 1.15-r1 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/x86_64/gzip-1.15-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gzip 1.15-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/gzip-1.15-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gzip 1.15-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gzip-1.15-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.15**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gzip=<version>`), sources in `ported/gzip/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gzip`; port one with `scripts/port-update gzip`.

<details><summary>recipe.sh</summary>

```bash
# GNU gzip. The SDP has its own gzip; this one installs in
# /usr/local/bin with the helper scripts (zgrep, zdiff, zless, zmore, ...).
VERSION=1.15
TARBALL=https://ftp.gnu.org/gnu/gzip/gzip-1.15.tar.xz
SHA256=9aa0cc780dec156b8282844833b342ab7cb08c25d2cd9a1869cdd0df31deff48
DEPS=""
BUILDSYS=autotools

# gunzip, zcat, zgrep and the other helpers are installed as #!/bin/bash
# scripts (configure's SHELL); a QNX target has no /bin/bash. They are POSIX
# sh scripts: run them with /bin/sh (hazard 105).
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  local f
  for f in gunzip gzexe uncompress zcat zcmp zdiff zegrep zfgrep zforce zgrep zless zmore znew; do
    sed -i '1s|^#!.*|#!/bin/sh|' "$STAGE$PREFIX/bin/$f" || return 1
  done
}
# zgrep and the other helpers call the grep that configure found on the build
# host by its full path (/usr/bin/grep); a target has it elsewhere. Let them
# find grep in PATH.
CONF_ENV=( ac_cv_path_GREP=grep )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
