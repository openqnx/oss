# srt 1.5.7

> SRT (Secure Reliable Transport): low-latency video transport over UDP -- libsrt and srt-live-transmit

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/Haivision/srt.git (tag `v1.5.7`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`openssl`](../openssl/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_srt`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `srt` (programs, shared libraries, run-time data) and `srt-dev` (headers, pkg-config/CMake files, static libraries; needs `srt`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`srt`](https://openqnx.github.io/oss/package/x86_64/srt.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/srt.html)) · [`srt-dev`](https://openqnx.github.io/oss/package/x86_64/srt-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/srt-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add srt` (dependencies come along); one version: `apk add srt=<version>` | `apk del srt` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install srt` (dependencies first) | `oss-get remove srt` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`srt-dev` the same way, by its own name (`apk add srt-dev`, `oss-get install srt-dev`, by hand with its own file and list `srt-dev.list`); remove it before `srt`, which it needs.

```sh
# on the QNX target, as root
apk add srt srt-dev
apk add qnx-test-srt && /usr/local/bin/qnx-port-tests/test_srt    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del srt srt-dev qnx-test-srt
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/srt.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/srt.list
rm var/lib/manual/srt.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild srt` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openssl
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.5.7 --recurse-submodules --shallow-submodules \
    https://github.com/Haivision/srt.git src/srt
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/srt < ports/srt/patches/0001-qnx-build.patch
patch -p1 -d src/srt < ports/srt/patches/0002-qnx-udp-socket-buffers.patch
```

**[`0001-qnx-build.patch`](patches/0001-qnx-build.patch)** — Build on QNX: system detection, byte order header, no <features.h>.

> SRT's CMakeLists.txt knows a fixed list of systems and stops on any other
> ("Unsupported system: QNX"). QNX is a POSIX system for its purposes
> (pthreads, clock_gettime(CLOCK_MONOTONIC), symbolic links for the library
> names), so it joins the POSIX group; no system macro is defined, which
> makes the sources take their portable paths: srt_epoll watches system
> sockets with select(), as on every system that is neither Linux nor a BSD
> (QNX's epoll is itself a compatibility layer on top of poll()), and the
> close-on-exec flag is set with SOCK_CLOEXEC or fcntl(). CMake reports the
> QNX compiler driver as "QCC"; it is GCC, so it is listed with the
> GNU-compatible compilers (warning flags, C++11 default).
>
> srtcore/utilities.h takes the byte order conversions (htobe32(), be64toh(),
> ...) from <endian.h> or <sys/endian.h>, neither of which QNX has: there
> they are in <net/netbyte.h>, with BYTE_ORDER in <sys/param.h>.
>
> srtcore/srt_compat.c includes glibc's <features.h> on every __unix__
> system that is not a BSD or Solaris; QNX defines __unix__ and has no such
> header. The strerror_r() used after it is already the POSIX one for C
> libraries other than glibc.

Touches: `CMakeLists.txt`, `srtcore/srt_compat.c`, `srtcore/utilities.h` · Upstream status: QNX-specific

**[`0002-qnx-udp-socket-buffers.patch`](patches/0002-qnx-udp-socket-buffers.patch)** — UDP socket options on QNX as on the BSD systems

> QNX's network stack is FreeBSD's: setsockopt(SO_RCVBUF) fails with ENOBUFS
> when the size is above the system maximum (2 MiB), it is not reduced to it.
> SRT asks for 12 MB, so no socket could be bound or connected: "Connection
> setup failure: unable to create/configure SRT socket". QNX takes the BSD
> branch, with 1 MiB as the fallback size, and BSD's receive time-out.

Touches: `srtcore/channel.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/srt -B build/$QNX_ARCH/srt -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DENABLE_SHARED=ON \
      -DENABLE_STATIC=ON \
      -DENABLE_APPS=ON \
      -DENABLE_ENCRYPTION=ON \
      -DENABLE_TESTING=OFF \
      -DENABLE_UNITTESTS=OFF \
      -DENABLE_EXAMPLES=OFF \
      -DENABLE_CXX_DEPS=OFF
cmake --build build/$QNX_ARCH/srt -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/srt
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- SRT (Secure Reliable Transport): low-latency live video transport over UDP with retransmission, AES encryption and connection bonding -- libsrt (C API), and the srt-live-transmit, srt-file-transmit and srt-tunnel programs. Used by broadcast contribution links and remote cameras; GStreamer's srtsrc/srtsink and FFmpeg's srt:// protocol are built on it.
- openssl: AES-CTR/GCM payload encryption and the key wrap (libcrypto).
- Shared and static library, the programs, no unit tests or examples. ENABLE_CXX_DEPS=OFF: it copies the compiler's implicit C++ link libraries into srt.pc's Libs.private, which for a cross toolchain are paths of the build machine. QNX support is patches/0001 (upstream's build system has none).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH srt`.

### 5. What it installs

16 files under `/usr/local`: 3 shared-library entries, 4 programs, 6 headers.

```
/usr/local/lib/libsrt.so
/usr/local/lib/libsrt.so.1.5
/usr/local/lib/libsrt.so.1.5.7
/usr/local/bin/srt-ffplay
/usr/local/bin/srt-file-transmit
/usr/local/bin/srt-live-transmit
/usr/local/bin/srt-tunnel
```

The complete list is `stage/<arch>/.manifest/srt` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa srt
ls dists/8.0/*/ | grep '^srt-'
```

This writes `srt-<ver>-r0.tar.gz` (run time) and `srt-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add srt
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/srt-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/srt-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_srt`](../../tests/src/) links srt the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-srt`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-srt
/usr/local/bin/qnx-port-tests/test_srt
```

```
== srt ==
  ok   ...
PASS srt
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_srt` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_srt`](../../tests/src/) -- a program linked against srt the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 1.5.7 (header and srt_getversion)
   - srt_startup
   - both ends in state SRTS_CONNECTED
   - srt-live-transmit started, its SRT listener accepts a connection
   - srt_cleanup

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | srt 1.5.7-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/srt-1.5.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | srt 1.5.7-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/srt-1.5.7-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | srt 1.5.7-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/srt-1.5.7-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | srt 1.5.7-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/srt-1.5.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | srt 1.5.7-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/srt-1.5.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | srt 1.5.7-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/srt-1.5.7-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.5.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add srt=<version>`), sources in `ported/srt/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates srt`; port one with `scripts/port-update srt`.

<details><summary>recipe.sh</summary>

```bash
# SRT (Secure Reliable Transport): low-latency live video transport over
# UDP with retransmission, AES encryption and connection bonding -- libsrt
# (C API), and the srt-live-transmit, srt-file-transmit and srt-tunnel
# programs. Used by broadcast contribution links and remote cameras;
# GStreamer's srtsrc/srtsink and FFmpeg's srt:// protocol are built on it.
VERSION=1.5.7; GIT=https://github.com/Haivision/srt.git; REF=v1.5.7
# openssl: AES-CTR/GCM payload encryption and the key wrap (libcrypto).
DEPS="openssl"
BUILDSYS=cmake
# Shared and static library, the programs, no unit tests or examples.
# ENABLE_CXX_DEPS=OFF: it copies the compiler's implicit C++ link libraries
# into srt.pc's Libs.private, which for a cross toolchain are paths of the
# build machine.
# QNX support is patches/0001 (upstream's build system has none).
CMAKE_ARGS_EXTRA=( -DENABLE_SHARED=ON -DENABLE_STATIC=ON -DENABLE_APPS=ON -DENABLE_ENCRYPTION=ON
                   -DENABLE_TESTING=OFF -DENABLE_UNITTESTS=OFF -DENABLE_EXAMPLES=OFF
                   -DENABLE_CXX_DEPS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
