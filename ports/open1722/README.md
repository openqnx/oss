# open1722 0.9.8

> IEEE 1722 (AVTP) protocol library: audio/video, CAN, LIN and sensor data over Ethernet (COVESA)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/COVESA/Open1722.git (tag `v0.9.8`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_open1722`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `open1722` (programs, shared libraries, run-time data) and `open1722-dev` (headers, pkg-config/CMake files, static libraries; needs `open1722`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`open1722`](https://openqnx.github.io/oss/package/x86_64/open1722.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/open1722.html)) · [`open1722-dev`](https://openqnx.github.io/oss/package/x86_64/open1722-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/open1722-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add open1722` (dependencies come along); one version: `apk add open1722=<version>` | `apk del open1722` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install open1722` (dependencies first) | `oss-get remove open1722` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`open1722-dev` the same way, by its own name (`apk add open1722-dev`, `oss-get install open1722-dev`, by hand with its own file and list `open1722-dev.list`); remove it before `open1722`, which it needs.

```sh
# on the QNX target, as root
apk add open1722 open1722-dev
apk add qnx-test-open1722 && /usr/local/bin/qnx-port-tests/test_open1722    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del open1722 open1722-dev qnx-test-open1722
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/open1722.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/open1722.list
rm var/lib/manual/open1722.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild open1722` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v0.9.8 --recurse-submodules --shallow-submodules \
    https://github.com/COVESA/Open1722.git src/open1722
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/open1722 < ports/open1722/patches/0001-quote-system-name.patch
```

**[`0001-quote-system-name.patch`](patches/0001-quote-system-name.patch)** — build: quote the system name in if()

> if(${CMAKE_SYSTEM_NAME} STREQUAL "QNX") expands to if(QNX STREQUAL "QNX"), and
> an unquoted word in if() is replaced by the variable of that name when there is
> one. QNX is set in cross builds (toolchain file), so the test compared its value
> with "QNX", no library was added and configure stopped.

Touches: `src/CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/open1722 -B build/$QNX_ARCH/open1722 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DCCACHE_BIN=CCACHE_BIN-NOTFOUND
cmake --build build/$QNX_ARCH/open1722 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/open1722
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Open1722 (COVESA): packs and unpacks IEEE 1722 (AVTP) packets -- audio and video streams (AAF, CVF, RVF, CRF) and the ACF formats that carry CAN, CAN XL, LIN, FlexRay, MOST, GPIO, I2C and sensor data over automotive Ethernet. The library handles packet buffers only and opens no socket; upstream's CMake builds it on QNX as it is. Not built: the example talkers and listeners. They send through Linux AF_PACKET sockets, timerfd and SocketCAN, none of which QNX has. On QNX a program sends the packets through BPF (/dev/bpf, EtherType 0x22F0), or as IEEE 1722 over UDP with ordinary sockets. libopen1722custom, which upstream installs too, is the same code.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH open1722`.

### 5. What it installs

47 files under `/usr/local`: 4 shared-library entries, 39 headers.

```
/usr/local/lib/libopen1722.so
/usr/local/lib/libopen1722.so.0.1.0
/usr/local/lib/libopen1722custom.so
/usr/local/lib/libopen1722custom.so.0.1.0
```

The complete list is `stage/<arch>/.manifest/open1722` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa open1722
ls dists/8.0/*/ | grep '^open1722-'
```

This writes `open1722-<ver>-r0.tar.gz` (run time) and `open1722-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add open1722
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/open1722-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/open1722-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_open1722`](../../tests/src/) links open1722 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-open1722`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-open1722
/usr/local/bin/qnx-port-tests/test_open1722
```

```
== open1722 ==
  ok   ...
PASS open1722
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_open1722` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_open1722`](../../tests/src/) -- a program linked against open1722 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - TSCF version 0 header is 24 octets
   - subtype 0x05 (TSCF), sv set
   - sequence number in octet 2, tv bit
   - stream ID big-endian in octets 4-11
   - timestamp big-endian in octets 12-15
   - ACF_CAN message, 6 quadlets
   - 2 octets of padding, extended identifier
   - identifier and data
   - valid in 24 octets, cut short in 23
   - UDP sockets on the loopback interface
   - the 48 octet packet arrives
   - received: valid, stream ID
   - received: CAN identifier, bus 5
   - received: 6 data octets

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open1722 0.9.8-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/open1722-0.9.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open1722 0.9.8-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/open1722-0.9.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open1722 0.9.8-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/open1722-0.9.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | open1722 0.9.8-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/open1722-0.9.8-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.9.8**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add open1722=<version>`), sources in `ported/open1722/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates open1722`; port one with `scripts/port-update open1722`.

<details><summary>recipe.sh</summary>

```bash
# Open1722 (COVESA): packs and unpacks IEEE 1722 (AVTP) packets -- audio and
# video streams (AAF, CVF, RVF, CRF) and the ACF formats that carry CAN, CAN XL,
# LIN, FlexRay, MOST, GPIO, I2C and sensor data over automotive Ethernet.
# The library handles packet buffers only and opens no socket; upstream's CMake
# builds it on QNX as it is.
# Not built: the example talkers and listeners. They send through Linux
# AF_PACKET sockets, timerfd and SocketCAN, none of which QNX has. On QNX a
# program sends the packets through BPF (/dev/bpf, EtherType 0x22F0), or as
# IEEE 1722 over UDP with ordinary sockets.
# libopen1722custom, which upstream installs too, is the same code.
VERSION=0.9.8; GIT=https://github.com/COVESA/Open1722.git; REF=v0.9.8
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DCCACHE_BIN=CCACHE_BIN-NOTFOUND )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
