# libxau 1.0.12

> X authorization file management library

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://gitlab.freedesktop.org/xorg/lib/libxau.git (tag `libXau-1.0.12`) |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`xorgproto`](../xorgproto/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libxau`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libxau` (programs, shared libraries, run-time data) and `libxau-dev` (headers, pkg-config/CMake files, static libraries; needs `libxau`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libxau`](https://openqnx.github.io/oss/package/x86_64/libxau.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxau.html)) · [`libxau-dev`](https://openqnx.github.io/oss/package/x86_64/libxau-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxau-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libxau` (dependencies come along); one version: `apk add libxau=<version>` | `apk del libxau` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libxau` (dependencies first) | `oss-get remove libxau` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libxau-dev` the same way, by its own name (`apk add libxau-dev`, `oss-get install libxau-dev`, by hand with its own file and list `libxau-dev.list`); remove it before `libxau`, which it needs.

```sh
# on the QNX target, as root
apk add libxau libxau-dev
apk add qnx-test-libxau && /usr/local/bin/qnx-port-tests/test_libxau    # its on-target test, from tests-8.0.6-<arch>-l
apk del libxau libxau-dev qnx-test-libxau
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libxau.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libxau.list
rm var/lib/manual/libxau.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libxau` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild xorgproto
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b libXau-1.0.12 --recurse-submodules --shallow-submodules \
    https://gitlab.freedesktop.org/xorg/lib/libxau.git src/libxau
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/libxau && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/libxau && cd build/$QNX_ARCH/libxau
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libxau/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libxau`.

### 5. What it installs

13 files under `/usr/local`: 2 shared-library entries, 1 headers.

```
/usr/local/lib/libXau.so
/usr/local/lib/libXau.so.6
```

The complete list is `stage/<arch>/.manifest/libxau` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libxau
ls dists/8.0/*/ | grep '^libxau-'
```

This writes `libxau-<ver>-r0.tar.gz` (run time) and `libxau-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libxau
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libxau-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libxau-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libxau`](../../tests/src/) links libxau the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libxau`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libxau
/usr/local/bin/qnx-port-tests/test_libxau
```

```
== libxau ==
  ok   ...
PASS libxau
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libxau` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libxau`](../../tests/src/) -- a program linked against libxau the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - XauLockAuth takes the lock
   - create auth file in /tmp
   - XauWriteAuth two entries
   - lock file removed by XauUnlockAuth
   - file size matches the Xauthority wire format
   - first entry reads back identical
   - second entry reads back identical
   - end of file after two entries
   - XauFileName honours XAUTHORITY
   - XauGetAuthByAddr finds the TCP entry
   - lookup by local host and display 7
   - no entry for display 8

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libxau 1.0.11-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libxau-1.0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libxau 1.0.11-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libxau-1.0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.11-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libxau-1.0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.12-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libxau-1.0.12-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.12-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libxau-1.0.12-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.12-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/libxau-1.0.12-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libxau 1.0.11-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/libxau-1.0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libxau 1.0.11-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libxau-1.0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.11-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libxau-1.0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.12-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libxau-1.0.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.12-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libxau-1.0.12-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxau 1.0.12-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libxau-1.0.12-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.12**. Kept from earlier: `1.0.11` ([recipe and patches](versions/1.0.11/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libxau=<version>`), sources in `ported/libxau/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libxau`; port one with `scripts/port-update libxau`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.0.12; GIT=https://gitlab.freedesktop.org/xorg/lib/libxau.git; REF=libXau-1.0.12
DEPS="xorgproto"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --disable-static )
do_patch() { cd "$SRCROOT" && autoreconf -fi; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
