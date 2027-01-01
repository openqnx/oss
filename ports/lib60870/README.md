# lib60870 2.4.1

> IEC 60870-5-101/104 telecontrol protocol library (client, server, master, slave)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/mz-automation/lib60870.git (tag `v2.4.1`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_lib60870`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `lib60870` (programs, shared libraries, run-time data) and `lib60870-dev` (headers, pkg-config/CMake files, static libraries; needs `lib60870`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`lib60870`](https://openqnx.github.io/oss/package/x86_64/lib60870.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lib60870.html)) · [`lib60870-dev`](https://openqnx.github.io/oss/package/x86_64/lib60870-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lib60870-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add lib60870` (dependencies come along); one version: `apk add lib60870=<version>` | `apk del lib60870` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install lib60870` (dependencies first) | `oss-get remove lib60870` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`lib60870-dev` the same way, by its own name (`apk add lib60870-dev`, `oss-get install lib60870-dev`, by hand with its own file and list `lib60870-dev.list`); remove it before `lib60870`, which it needs.

```sh
# on the QNX target, as root
apk add lib60870 lib60870-dev
apk add qnx-test-lib60870 && /usr/local/bin/qnx-port-tests/test_lib60870    # its on-target test, from tests-8.0.6-<arch>-l
apk del lib60870 lib60870-dev qnx-test-lib60870
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/lib60870.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/lib60870.list
rm var/lib/manual/lib60870.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild lib60870` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v2.4.1 --recurse-submodules --shallow-submodules \
    https://github.com/mz-automation/lib60870.git src/lib60870
```

The project lives in the `lib60870-C/` subdirectory of the repository.

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/lib60870 < ports/lib60870/patches/0001-qnx-hal.patch
```

**[`0001-qnx-hal.patch`](patches/0001-qnx-hal.patch)** — Build the platform layer for QNX.

> src/CMakeLists.txt picks the Linux sources for every Unix that is not
> macOS or FreeBSD, and socket_linux.c includes <linux/version.h>. QNX's
> network stack (io-sock) is FreeBSD's, so QNX gets the BSD socket layer,
> with the POSIX thread and time sources and the termios serial port.
>
> socket_bsd.c fills pollfd.events with POLL_IN, a SIGPOLL si_code that
> happens to be 1 on FreeBSD; QNX's <poll.h> does not declare it. The poll()
> event is POLLIN.

Touches: `lib60870-C/src/CMakeLists.txt`, `lib60870-C/src/hal/socket/bsd/socket_bsd.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/lib60870/lib60870-C -B build/$QNX_ARCH/lib60870 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_EXAMPLES=OFF \
      -DBUILD_TESTS=OFF
cmake --build build/$QNX_ARCH/lib60870 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/lib60870
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- lib60870-C: IEC 60870-5 telecontrol protocols in C -- IEC 60870-5-104 (CS 104, over TCP/IP: client, server and redundancy groups) and IEC 60870-5-101 (CS 101, over serial lines: balanced and unbalanced master and slave), with the application layer's information objects and the file service. SCADA masters and RTUs speak it. Built: liblib60870 (upstream's library name; shared and static) and the headers in include/lib60870. The platform layer for QNX is the BSD socket code with the POSIX thread and time sources and the termios serial port (patch 0001). Left out: TLS and secure authentication (the library takes Mbed TLS 2.28 or 3.6 from a source tree in dependencies/; ports/mbedtls is 4.x), the examples and the tests (neither is installed by upstream).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH lib60870`.

### 5. What it installs

22 files under `/usr/local`: 2 shared-library entries, 18 headers.

```
/usr/local/lib/liblib60870.so
/usr/local/lib/liblib60870.so.2.4.1
```

The complete list is `stage/<arch>/.manifest/lib60870` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa lib60870
ls dists/8.0/*/ | grep '^lib60870-'
```

This writes `lib60870-<ver>-r0.tar.gz` (run time) and `lib60870-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add lib60870
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/lib60870-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/lib60870-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_lib60870`](../../tests/src/) links lib60870 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-lib60870`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-lib60870
/usr/local/bin/qnx-port-tests/test_lib60870
```

```
== lib60870 ==
  ok   ...
PASS lib60870
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_lib60870` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_lib60870`](../../tests/src/) -- a program linked against lib60870 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 2.4.x
   - an ASDU takes objects of one type only (a float, then a single point is refused)
   - type M_ME_NC_1, cause spontaneous, common address 7, one element
   - names of the type and the cause
   - the element read back: address 70000 (three bytes), value 12.5
   - the payload is 8 bytes (3 address, 4 float, 1 quality)
   - CP56Time2a: a millisecond timestamp there and back (2023-11, second 20, 123 ms)
   - CS104_Slave_create
   - the server listens on 127.0.0.1
   - CS 104 application layer sizes: IOA 3, CA 2, COT 2
   - the client connects
   - the server reports the connection opened and counts one
   - STARTDT is confirmed; the server sees the connection activated
   - station interrogation is sent
   - the server's handler ran once; activation confirmation and termination arrive
   - scaled values 100..102 = -1, 23, 2300 with good quality
   - single points 300..302 = on, off, on, sent as a sequence
   - single command 5000=on reaches the server and is confirmed
   - a command for address 5001 is answered \"unknown information object address\"
   - a spontaneous short float (110 = -273.15) queued by the server arrives
   - the server sees the connection closed
   - and counts no open connection
   - CS104_Slave_stop
   - connecting to the stopped server fails

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lib60870 2.4.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/lib60870-2.4.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lib60870 2.4.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/lib60870-2.4.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lib60870 2.4.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/lib60870-2.4.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lib60870 2.4.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/lib60870-2.4.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.4.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add lib60870=<version>`), sources in `ported/lib60870/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates lib60870`; port one with `scripts/port-update lib60870`.

<details><summary>recipe.sh</summary>

```bash
# lib60870-C: IEC 60870-5 telecontrol protocols in C -- IEC 60870-5-104
# (CS 104, over TCP/IP: client, server and redundancy groups) and IEC
# 60870-5-101 (CS 101, over serial lines: balanced and unbalanced master and
# slave), with the application layer's information objects and the file
# service. SCADA masters and RTUs speak it.
#
# Built: liblib60870 (upstream's library name; shared and static) and the
# headers in include/lib60870. The platform layer for QNX is the BSD socket
# code with the POSIX thread and time sources and the termios serial port
# (patch 0001).
# Left out: TLS and secure authentication (the library takes Mbed TLS 2.28
# or 3.6 from a source tree in dependencies/; ports/mbedtls is 4.x), the
# examples and the tests (neither is installed by upstream).
VERSION=2.4.1; GIT=https://github.com/mz-automation/lib60870.git; REF=v2.4.1
SUBDIR=lib60870-C
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
