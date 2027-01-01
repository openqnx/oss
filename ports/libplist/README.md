# libplist 2.9.1

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/libimobiledevice/libplist.git (tag `2.9.1`) |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libplist`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libplist` (programs, shared libraries, run-time data) and `libplist-dev` (headers, pkg-config/CMake files, static libraries; needs `libplist`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libplist`](https://openqnx.github.io/oss/package/x86_64/libplist.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libplist.html)) · [`libplist-dev`](https://openqnx.github.io/oss/package/x86_64/libplist-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libplist-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libplist` (dependencies come along); one version: `apk add libplist=<version>` | `apk del libplist` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libplist` (dependencies first) | `oss-get remove libplist` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libplist-dev` the same way, by its own name (`apk add libplist-dev`, `oss-get install libplist-dev`, by hand with its own file and list `libplist-dev.list`); remove it before `libplist`, which it needs.

```sh
# on the QNX target, as root
apk add libplist libplist-dev
apk add qnx-test-libplist && /usr/local/bin/qnx-port-tests/test_libplist    # its on-target test, from tests-8.0.6-<arch>-l
apk del libplist libplist-dev qnx-test-libplist
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libplist.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libplist.list
rm var/lib/manual/libplist.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libplist` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 2.9.1 --recurse-submodules --shallow-submodules \
    https://github.com/libimobiledevice/libplist.git src/libplist
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
# A git checkout has no ./configure yet
( cd src/libplist && if [ -f autogen.sh ]; then NOCONFIGURE=1 ./autogen.sh; else autoreconf -fi; fi )
mkdir -p build/$QNX_ARCH/libplist && cd build/$QNX_ARCH/libplist
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libplist/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libplist: reads and writes Apple property lists (XML, binary, JSON, OpenStep), with a C++ interface; the base of the libimobiledevice libraries.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libplist`.

### 5. What it installs

23 files under `/usr/local`: 4 shared-library entries, 2 programs, 14 headers.

```
/usr/local/lib/libplist++-2.0.so
/usr/local/lib/libplist++-2.0.so.13
/usr/local/lib/libplist-2.0.so
/usr/local/lib/libplist-2.0.so.13
/usr/local/bin/plist2json
/usr/local/bin/plistutil
```

The complete list is `stage/<arch>/.manifest/libplist` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libplist
ls dists/8.0/*/ | grep '^libplist-'
```

This writes `libplist-<ver>-r0.tar.gz` (run time) and `libplist-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libplist
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libplist-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libplist-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libplist`](../../tests/src/) links libplist the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libplist`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libplist
/usr/local/bin/qnx-port-tests/test_libplist
```

```
== libplist ==
  ok   ...
PASS libplist
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libplist` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libplist`](../../tests/src/) -- a program linked against libplist the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the dictionary is written as XML
   - and as a binary plist starting with bplist00
   - the XML form reads back to the same values
   - the binary form reads back to the same values
   - a truncated XML plist is refused
   - a dictionary key without a value is refused
   - a dictionary of 5000 keys keeps every value

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.8.1-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/libplist-2.8.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.8.1-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/libplist-2.8.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.8.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libplist-2.8.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.9.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/libplist-2.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.9.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libplist-2.9.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.9.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libplist-2.9.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.8.1-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/libplist-2.8.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.8.1-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/libplist-2.8.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.8.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libplist-2.8.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.9.0-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/libplist-2.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.9.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libplist-2.9.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libplist 2.9.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libplist-2.9.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.9.1**. Kept from earlier: `2.8.1` ([recipe and patches](versions/2.8.1/)), `2.9.0` ([recipe and patches](versions/2.9.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libplist=<version>`), sources in `ported/libplist/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libplist`; port one with `scripts/port-update libplist`.

<details><summary>recipe.sh</summary>

```bash
# libplist: reads and writes Apple property lists (XML, binary, JSON,
# OpenStep), with a C++ interface; the base of the libimobiledevice libraries.
VERSION=2.9.1; GIT=https://github.com/libimobiledevice/libplist.git; REF=2.9.1
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
