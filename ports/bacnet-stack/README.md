# bacnet-stack 1.8.0

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/bacnet-stack/bacnet-stack.git (tag `bacnet-stack-1.8.0`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_bacnet_stack`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `bacnet-stack` (programs, shared libraries, run-time data) and `bacnet-stack-dev` (headers, pkg-config/CMake files, static libraries; needs `bacnet-stack`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`bacnet-stack`](https://openqnx.github.io/oss/package/x86_64/bacnet-stack.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bacnet-stack.html)) · [`bacnet-stack-dev`](https://openqnx.github.io/oss/package/x86_64/bacnet-stack-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bacnet-stack-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add bacnet-stack` (dependencies come along); one version: `apk add bacnet-stack=<version>` | `apk del bacnet-stack` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install bacnet-stack` (dependencies first) | `oss-get remove bacnet-stack` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`bacnet-stack-dev` the same way, by its own name (`apk add bacnet-stack-dev`, `oss-get install bacnet-stack-dev`, by hand with its own file and list `bacnet-stack-dev.list`); remove it before `bacnet-stack`, which it needs.

```sh
# on the QNX target, as root
apk add bacnet-stack bacnet-stack-dev
apk add qnx-test-bacnet-stack && /usr/local/bin/qnx-port-tests/test_bacnet_stack    # its on-target test, from tests-8.0.6-<arch>
apk del bacnet-stack bacnet-stack-dev qnx-test-bacnet-stack
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/bacnet-stack.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/bacnet-stack.list
rm var/lib/manual/bacnet-stack.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild bacnet-stack` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b bacnet-stack-1.8.0 --recurse-submodules --shallow-submodules \
    https://github.com/bacnet-stack/bacnet-stack.git src/bacnet-stack
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/bacnet-stack < ports/bacnet-stack/patches/0001-qnx-port-directory.patch
patch -p1 -d src/bacnet-stack < ports/bacnet-stack/patches/0002-qnx-bsd-port-headers.patch
```

**[`0001-qnx-port-directory.patch`](patches/0001-qnx-port-directory.patch)** — QNX was not one of the platforms CMakeLists.txt knows, so no port directory was chosen and every application failed on a missing bacport.h. QNX has BSD sockets and getifaddrs() and a POSIX clock_gettime(), so it builds the BSD port (ports/bsd, plus ports/posix for files), without the Mach clock the Apple branch selects. MS/TP, ARCNET and Ethernet datalinks are left out as on the other non-Linux ports. (The branch tests if(QNX): CMake defines QNX as a variable on that platform, so ${CMAKE_SYSTEM_NAME} STREQUAL "QNX" would compare 1 with QNX and never match.)

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

**[`0002-qnx-bsd-port-headers.patch`](patches/0002-qnx-bsd-port-headers.patch)** — The BSD port's headers are macOS/FreeBSD-shaped: bacport.h includes libdispatch (used only by the MS/TP port, which QNX does not build) and the kernel-side <net/route.h>, <net/if_var.h> and <netinet/in_var.h>, which QNX does not provide or cannot compile standalone; bip-init.c includes <net/route.h> (for the routing-socket sysctl that finds the default interface) before anything declares struct sockaddr. On QNX skip the unused headers and include <sys/socket.h> first.

> As of 1.8.0 upstream guards <dispatch/dispatch.h> and <net/if_var.h> for QNX itself and includes <sys/socket.h> ahead of <net/route.h> in bip-init.c; what is left here is <net/route.h> and <netinet/in_var.h> in bacport.h. Neither is used outside bip-init.c (which includes <net/route.h> on its own), and <netinet/in_var.h> includes <netinet6/in6_var.h>, which QNX's headers compile only with GNU extensions (fails under -std=c99).

Touches: `ports/bsd/bacport.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/bacnet-stack -B build/$QNX_ARCH/bacnet-stack -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBACDL_BSC=OFF
cmake --build build/$QNX_ARCH/bacnet-stack -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/bacnet-stack
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- bacnet-stack: BACnet protocol stack (building automation) -- library and command line tools (bacrd, bacwp, bacwi, server ...). Ported by request; see ports/bacnet-stack/README.md.
- BACnet/IP and BACnet/IPv6 datalinks (the defaults) through the BSD port of the stack (patch 0001); MS/TP (serial), ARCNET and raw Ethernet stay off as upstream's default. Secure Connect (BSC) would need libwebsockets: off.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH bacnet-stack`.

### 5. What it installs

329 files under `/usr/local`: 1 shared-library entries, 50 programs, 274 headers.

```
/usr/local/lib/libbacnet-stack.so
/usr/local/bin/bacabort
/usr/local/bin/bacackalarm
/usr/local/bin/bacale
/usr/local/bin/bacapdu
/usr/local/bin/bacarf
/usr/local/bin/bacawf
/usr/local/bin/bacbasic
/usr/local/bin/bacco
/usr/local/bin/bacdcc
/usr/local/bin/bacdiscover
/usr/local/bin/bacdo
/usr/local/bin/bacepics
/usr/local/bin/bacerror
/usr/local/bin/bacevent
/usr/local/bin/bacgas
...
```

The complete list is `stage/<arch>/.manifest/bacnet-stack` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa bacnet-stack
ls dists/8.0/*/ | grep '^bacnet-stack-'
```

This writes `bacnet-stack-<ver>-r0.tar.gz` (run time) and `bacnet-stack-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add bacnet-stack
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/bacnet-stack-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/bacnet-stack-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_bacnet_stack`](../../tests/src/) links bacnet-stack the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-bacnet-stack`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-bacnet-stack
/usr/local/bin/qnx-port-tests/test_bacnet_stack
```

```
== bacnet-stack ==
  ok   ...
PASS bacnet-stack
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_bacnet_stack` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_bacnet_stack`](../../tests/src/) -- a program linked against bacnet-stack the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ReadProperty request bytes (invoke 7, AI:5, present-value)
   - ReadProperty request decoded
   - REAL 21.5 encodes as 44 41 AC 00 00
   - REAL decoded
   - character string: tag, length, ANSI X3.4
   - character string decoded
   - object type name
   - property name

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bacnet-stack 1.7.0-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/bacnet-stack-1.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bacnet-stack 1.8.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/bacnet-stack-1.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bacnet-stack 1.8.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/bacnet-stack-1.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bacnet-stack 1.7.0-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/bacnet-stack-1.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bacnet-stack 1.8.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/bacnet-stack-1.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bacnet-stack 1.8.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/bacnet-stack-1.8.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.8.0**. Kept from earlier: `1.7.0` ([recipe and patches](versions/1.7.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add bacnet-stack=<version>`), sources in `ported/bacnet-stack/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates bacnet-stack`; port one with `scripts/port-update bacnet-stack`.

<details><summary>recipe.sh</summary>

```bash
# bacnet-stack: BACnet protocol stack (building automation) -- library and command line tools (bacrd, bacwp, bacwi, server ...). Ported by request; see ports/bacnet-stack/README.md.
VERSION=1.8.0; GIT=https://github.com/bacnet-stack/bacnet-stack.git; REF=bacnet-stack-1.8.0
DEPS=""
BUILDSYS=cmake
# BACnet/IP and BACnet/IPv6 datalinks (the defaults) through the BSD port of
# the stack (patch 0001); MS/TP (serial), ARCNET and raw Ethernet stay off as
# upstream's default. Secure Connect (BSC) would need libwebsockets: off.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DBUILD_SHARED_LIBS=ON -DBACDL_BSC=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
