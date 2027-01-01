# libiec61850 1.6.3

> IEC 61850 MMS client/server, GOOSE and Sampled Values library

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/mz-automation/libiec61850.git (tag `v1.6.3`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libiec61850`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libiec61850` (programs, shared libraries, run-time data) and `libiec61850-dev` (headers, pkg-config/CMake files, static libraries; needs `libiec61850`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libiec61850`](https://openqnx.github.io/oss/package/x86_64/libiec61850.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libiec61850.html)) · [`libiec61850-dev`](https://openqnx.github.io/oss/package/x86_64/libiec61850-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libiec61850-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libiec61850` (dependencies come along); one version: `apk add libiec61850=<version>` | `apk del libiec61850` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libiec61850` (dependencies first) | `oss-get remove libiec61850` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libiec61850-dev` the same way, by its own name (`apk add libiec61850-dev`, `oss-get install libiec61850-dev`, by hand with its own file and list `libiec61850-dev.list`); remove it before `libiec61850`, which it needs.

```sh
# on the QNX target, as root
apk add libiec61850 libiec61850-dev
apk add qnx-test-libiec61850 && /usr/local/bin/qnx-port-tests/test_libiec61850    # its on-target test, from tests-8.0.6-<arch>-l
apk del libiec61850 libiec61850-dev qnx-test-libiec61850
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libiec61850.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libiec61850.list
rm var/lib/manual/libiec61850.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libiec61850` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.6.3 --recurse-submodules --shallow-submodules \
    https://github.com/mz-automation/libiec61850.git src/libiec61850
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libiec61850 < ports/libiec61850/patches/0001-qnx-hal.patch
```

**[`0001-qnx-hal.patch`](patches/0001-qnx-hal.patch)** — Build the platform layer for QNX.

> hal/CMakeLists.txt picks the Linux sources for every Unix that is not
> macOS or FreeBSD. QNX cannot build them: socket_linux.c includes
> <linux/version.h> and ethernet_linux.c uses AF_PACKET sockets. QNX's
> network stack (io-sock) is FreeBSD's, so QNX gets the BSD socket layer and
> the BPF Ethernet layer (GOOSE and Sampled Values frames), with the POSIX
> thread, time and file sources.
>
> Two changes in those sources:
> - socket_bsd.c fills pollfd.events with POLL_IN, a SIGPOLL si_code that
>   happens to be 1 on FreeBSD; QNX's <poll.h> does not declare it. The
>   poll() event is POLLIN.
> - QNX's struct dirent has no d_type: FileSystem_readDirectory() asks
>   fstatat() whether an entry is a directory.

Touches: `hal/CMakeLists.txt`, `hal/filesystem/linux/file_provider_linux.c`, `hal/socket/bsd/socket_bsd.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libiec61850 -B build/$QNX_ARCH/libiec61850 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_EXAMPLES=OFF \
      -DBUILD_TESTS=OFF \
      -DBUILD_PYTHON_BINDINGS=OFF
cmake --build build/$QNX_ARCH/libiec61850 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libiec61850
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libiec61850: IEC 61850 for substation and power utility automation -- an MMS client and server (data model, data sets, reporting, control, setting groups, file services, logging API), GOOSE and Sampled Values publishers and subscribers, and an SNTP client, in C. Built: libiec61850 (shared and static), libhal (the platform layer, static) and the headers in include/libiec61850. The platform layer for QNX is the BSD socket and BPF Ethernet code with the POSIX thread, time and file sources (patch 0001). Left out: - TLS (and with it R-GOOSE/R-SMV): the library supports Mbed TLS 2.28 and 3.6 from a source tree in third_party/, or one exact OpenSSL release unpacked under dependencies/; ports/mbedtls is 4.x, whose API the TLS layer does not know. - the SQLite log storage driver (needs the SQLite amalgamation in third_party/sqlite); the logging API takes an application's own storage. - the examples (not installed by upstream), the Python and .NET bindings.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libiec61850`.

### 5. What it installs

38 files under `/usr/local`: 2 shared-library entries, 32 headers.

```
/usr/local/lib/libiec61850.so
/usr/local/lib/libiec61850.so.1.6.3
```

The complete list is `stage/<arch>/.manifest/libiec61850` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libiec61850
ls dists/8.0/*/ | grep '^libiec61850-'
```

This writes `libiec61850-<ver>-r0.tar.gz` (run time) and `libiec61850-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libiec61850
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libiec61850-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libiec61850-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libiec61850`](../../tests/src/) links libiec61850 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libiec61850`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libiec61850
/usr/local/bin/qnx-port-tests/test_libiec61850
```

```
== libiec61850 ==
  ok   ...
PASS libiec61850
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libiec61850` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libiec61850`](../../tests/src/) -- a program linked against libiec61850 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 1.6.3
   - dynamic model: device, nodes, MV/SPS/SPC objects and their attributes
   - the model finds a node by its object reference
   - AnIn1.mag.f is FLOAT32 with FC=MX
   - IedServer_create
   - the server listens on 127.0.0.1
   - server side: values set and read back
   - the client connects (MMS association)
   - the server counts one open connection
   - MMS identify returns the identity the server was given
   - logical device list: qnxDEV1
   - logical nodes: LLN0, GGIO1
   - data objects of GGIO1: AnIn1, Ind1, SPCSO1
   - data sets of LLN0: events
   - data attributes of AnIn1: mag, q, t
   - read AnIn1.mag.f = 21.5
   - after the server's update the client reads -42.25
   - read Ind1.stVal = true
   - read the whole AnIn1 with FC=MX: a structure of mag, q, t
   - an object that does not exist gives an error or a data access error value, not data
   - a write the access policy denies: IED_ERROR_ACCESS_DENIED
   - data set events: two members, -42.25 and true
   - control object SPCSO1: direct control with normal security
   - operate(true) reaches the server's control handler
   - and the status value SPCSO1.stVal is true
   - ... and 8 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libiec61850 1.6.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libiec61850-1.6.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libiec61850 1.6.3-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libiec61850-1.6.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libiec61850 1.6.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libiec61850-1.6.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libiec61850 1.6.3-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libiec61850-1.6.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.6.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libiec61850=<version>`), sources in `ported/libiec61850/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libiec61850`; port one with `scripts/port-update libiec61850`.

<details><summary>recipe.sh</summary>

```bash
# libiec61850: IEC 61850 for substation and power utility automation -- an
# MMS client and server (data model, data sets, reporting, control, setting
# groups, file services, logging API), GOOSE and Sampled Values publishers
# and subscribers, and an SNTP client, in C.
#
# Built: libiec61850 (shared and static), libhal (the platform layer, static)
# and the headers in include/libiec61850.
# The platform layer for QNX is the BSD socket and BPF Ethernet code with
# the POSIX thread, time and file sources (patch 0001).
# Left out:
# - TLS (and with it R-GOOSE/R-SMV): the library supports Mbed TLS 2.28 and
#   3.6 from a source tree in third_party/, or one exact OpenSSL release
#   unpacked under dependencies/; ports/mbedtls is 4.x, whose API the TLS
#   layer does not know.
# - the SQLite log storage driver (needs the SQLite amalgamation in
#   third_party/sqlite); the logging API takes an application's own storage.
# - the examples (not installed by upstream), the Python and .NET bindings.
VERSION=1.6.3; GIT=https://github.com/mz-automation/libiec61850.git; REF=v1.6.3
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -DBUILD_PYTHON_BINDINGS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
