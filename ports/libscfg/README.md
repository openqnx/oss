# libscfg 0.2.0

> C library for the scfg configuration file format

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://codeberg.org/emersion/libscfg.git (tag `v0.2.0`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libscfg`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libscfg` (programs, shared libraries, run-time data) and `libscfg-dev` (headers, pkg-config/CMake files, static libraries; needs `libscfg`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libscfg`](https://openqnx.github.io/oss/package/x86_64/libscfg.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libscfg.html)) · [`libscfg-dev`](https://openqnx.github.io/oss/package/x86_64/libscfg-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libscfg-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libscfg` (dependencies come along); one version: `apk add libscfg=<version>` | `apk del libscfg` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libscfg` (dependencies first) | `oss-get remove libscfg` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libscfg-dev` the same way, by its own name (`apk add libscfg-dev`, `oss-get install libscfg-dev`, by hand with its own file and list `libscfg-dev.list`); remove it before `libscfg`, which it needs.

```sh
# on the QNX target, as root
apk add libscfg libscfg-dev
apk add qnx-test-libscfg && /usr/local/bin/qnx-port-tests/test_libscfg    # its on-target test, from tests-8.0.6-<arch>-l
apk del libscfg libscfg-dev qnx-test-libscfg
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libscfg.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libscfg.list
rm var/lib/manual/libscfg.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libscfg` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v0.2.0 --recurse-submodules --shallow-submodules \
    https://codeberg.org/emersion/libscfg.git src/libscfg
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libscfg < ports/libscfg/patches/0001-qnx-skip-memstream-test.patch
```

**[`0001-qnx-skip-memstream-test.patch`](patches/0001-qnx-skip-memstream-test.patch)** — Do not build the unit test on QNX (it needs fmemopen() and open_memstream()).

> The library builds as it is. Its unit test (test.c) feeds the parser through
> fmemopen() and collects the formatter's output through open_memstream();
> QNX 8's C library has neither, so the test program does not compile. It is
> not built when the host system is QNX; parsing and formatting are checked by
> this port's own test on the target instead.

Touches: `meson.build` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libscfg src/libscfg \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both
ninja -C build/$QNX_ARCH/libscfg
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libscfg install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libscfg: a small C library for scfg, the simple configuration file format (directives with parameters and nested blocks) used by kanshi and other wlroots-related tools.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libscfg`.

### 5. What it installs

6 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libscfg.so
/usr/local/lib/libscfg.so.0.2.0
/usr/local/lib/libscfg.so.2
```

The complete list is `stage/<arch>/.manifest/libscfg` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libscfg
ls dists/8.0/*/ | grep '^libscfg-'
```

This writes `libscfg-<ver>-r0.tar.gz` (run time) and `libscfg-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libscfg
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libscfg-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libscfg-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libscfg`](../../tests/src/) links libscfg the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libscfg`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libscfg
/usr/local/bin/qnx-port-tests/test_libscfg
```

```
== libscfg ==
  ok   ...
PASS libscfg
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libscfg` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libscfg`](../../tests/src/) -- a program linked against libscfg the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - temporary directory
   - configuration written
   - scfg_load_file
   - 4 top-level directives (comment and blank line skipped)
   - listen 0.0.0.0 8080
   - listen is on line 2
   - title has 3 parameters
   - double quotes, single quotes and a backslash escape resolved
   - profile docked { 3 children }
   - output HDMI-A-1 ... position 0,0
   - that child is on line 6
   - nested { deep value }
   - a directive without parameters
   - scfg_format_file
   - the formatted file parses back to 4 directives
   - parameters with spaces survive the round trip
   - the nested blocks survive the round trip
   - an unclosed block is refused
   - an unterminated quote is refused
   - a missing file is an error

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libscfg 0.2.0-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/aarch64le/libscfg-0.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libscfg 0.2.0-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/x86_64/libscfg-0.2.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libscfg=<version>`), sources in `ported/libscfg/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libscfg`; port one with `scripts/port-update libscfg`.

<details><summary>recipe.sh</summary>

```bash
# libscfg: a small C library for scfg, the simple configuration file format
# (directives with parameters and nested blocks) used by kanshi and other
# wlroots-related tools.
VERSION=0.2.0; GIT=https://codeberg.org/emersion/libscfg.git; REF=v0.2.0
DEPS=""
BUILDSYS=meson
MESON_ARGS_EXTRA=( )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
