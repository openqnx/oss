# pkgconf 3.0.12

> Tool and library for managing compiler and linker flags (pkg-config)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://distfiles.ariadne.space/pkgconf/pkgconf-3.0.12.tar.xz |
| SHA-256 | `0f97be8a3e716e5fb8b9269dc66585a5904a51e85086c160d37d4d5f7cd1c2df` |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_pkgconf`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `pkgconf` (programs, shared libraries, run-time data) and `pkgconf-dev` (headers, pkg-config/CMake files, static libraries; needs `pkgconf`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`pkgconf`](https://openqnx.github.io/oss/package/x86_64/pkgconf.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pkgconf.html)) · [`pkgconf-dev`](https://openqnx.github.io/oss/package/x86_64/pkgconf-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/pkgconf-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add pkgconf` (dependencies come along); one version: `apk add pkgconf=<version>` | `apk del pkgconf` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install pkgconf` (dependencies first) | `oss-get remove pkgconf` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`pkgconf-dev` the same way, by its own name (`apk add pkgconf-dev`, `oss-get install pkgconf-dev`, by hand with its own file and list `pkgconf-dev.list`); remove it before `pkgconf`, which it needs.

```sh
# on the QNX target, as root
apk add pkgconf pkgconf-dev
apk add qnx-test-pkgconf && /usr/local/bin/qnx-port-tests/test_pkgconf    # its on-target test, from tests-8.0.6-<arch>-p
apk del pkgconf pkgconf-dev qnx-test-pkgconf
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/pkgconf.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/pkgconf.list
rm var/lib/manual/pkgconf.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild pkgconf` performs exactly the same steps (2–5) in one command.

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
URL=https://distfiles.ariadne.space/pkgconf/pkgconf-3.0.12.tar.xz
mkdir -p dist src/pkgconf
curl -fL -o dist/$(basename $URL) $URL
echo "0f97be8a3e716e5fb8b9269dc66585a5904a51e85086c160d37d4d5f7cd1c2df  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/pkgconf --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/pkgconf src/pkgconf \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both
ninja -C build/$QNX_ARCH/pkgconf
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/pkgconf install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- The release tarball: pkgconf's git tree needs autoreconf and the tarball ships a generated configure.  It also carries its own meson.build, which is the simpler path here (3.x deprecates the Autotools build; Meson is the supported one). 3.x: libpkgconf.so.8 (soversion set in meson.build, was .so.5 in 2.3.0), and it also installs the bomtool, spdxtool and pccritic programs.
- A *target* pkg-config, for software built on the target itself.  The cross build on this machine uses hosttools/bin/pkg-config-native and never this binary -- so nothing in the workspace depends on it, and it is here because a QNX image that carries development headers wants one. 3.x dropped the "tests" option: its test programs are not built by default.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH pkgconf`.

### 5. What it installs

25 files under `/usr/local`: 3 shared-library entries, 4 programs, 5 headers.

```
/usr/local/lib/libpkgconf.so
/usr/local/lib/libpkgconf.so.8
/usr/local/lib/libpkgconf.so.8.0.0
/usr/local/bin/bomtool
/usr/local/bin/pccritic
/usr/local/bin/pkgconf
/usr/local/bin/spdxtool
```

The complete list is `stage/<arch>/.manifest/pkgconf` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa pkgconf
ls dists/8.0/*/ | grep '^pkgconf-'
```

This writes `pkgconf-<ver>-r0.tar.gz` (run time) and `pkgconf-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add pkgconf
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/pkgconf-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/pkgconf-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_pkgconf`](../../tests/src/) links pkgconf the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-pkgconf`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-pkgconf
/usr/local/bin/qnx-port-tests/test_pkgconf
```

```
== pkgconf ==
  ok   ...
PASS pkgconf
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_pkgconf` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_pkgconf`](../../tests/src/) -- a program linked against pkgconf the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --exists qtop
   - --exists qbase >= 1.4.1
   - 1.4.2 is not > 1.4.10
   - --atleast-version=1.4
   - --max-version=1.4 fails for 1.4.2
   - missing module: --exists fails
   - unsatisfied Requires: error names qbase

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | pkgconf 2.3.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/pkgconf-2.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | pkgconf 2.3.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/pkgconf-2.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 2.3.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/pkgconf-2.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 2.3.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/pkgconf-2.3.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 3.0.11-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/pkgconf-3.0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 3.0.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/pkgconf-3.0.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | pkgconf 2.3.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/pkgconf-2.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | pkgconf 2.3.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/pkgconf-2.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 2.3.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/pkgconf-2.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 2.3.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/pkgconf-2.3.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 3.0.11-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/pkgconf-3.0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | pkgconf 3.0.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/pkgconf-3.0.12-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.0.12**. Kept from earlier: `2.3.0` ([recipe and patches](versions/2.3.0/)), `3.0.11` ([recipe and patches](versions/3.0.11/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add pkgconf=<version>`), sources in `ported/pkgconf/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates pkgconf`; port one with `scripts/port-update pkgconf`.

<details><summary>recipe.sh</summary>

```bash
VERSION=3.0.12
# The release tarball: pkgconf's git tree needs autoreconf and the tarball
# ships a generated configure.  It also carries its own meson.build, which is
# the simpler path here (3.x deprecates the Autotools build; Meson is the
# supported one). 3.x: libpkgconf.so.8 (soversion set in meson.build, was .so.5
# in 2.3.0), and it also installs the bomtool, spdxtool and pccritic programs.
TARBALL=https://distfiles.ariadne.space/pkgconf/pkgconf-3.0.12.tar.xz
SHA256=0f97be8a3e716e5fb8b9269dc66585a5904a51e85086c160d37d4d5f7cd1c2df
BUILDSYS=meson
# A *target* pkg-config, for software built on the target itself.  The cross
# build on this machine uses hosttools/bin/pkg-config-native and never this
# binary -- so nothing in the workspace depends on it, and it is here because
# a QNX image that carries development headers wants one.
# 3.x dropped the "tests" option: its test programs are not built by default.
MESON_ARGS_EXTRA=( )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
