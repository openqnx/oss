# libnfc 1.8.0

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/nfc-tools/libnfc.git (tag `libnfc-1.8.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libnfc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libnfc` (programs, shared libraries, run-time data) and `libnfc-dev` (headers, pkg-config/CMake files, static libraries; needs `libnfc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libnfc`](https://openqnx.github.io/oss/package/x86_64/libnfc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libnfc.html)) · [`libnfc-dev`](https://openqnx.github.io/oss/package/x86_64/libnfc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libnfc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libnfc` (dependencies come along); one version: `apk add libnfc=<version>` | `apk del libnfc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libnfc` (dependencies first) | `oss-get remove libnfc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libnfc-dev` the same way, by its own name (`apk add libnfc-dev`, `oss-get install libnfc-dev`, by hand with its own file and list `libnfc-dev.list`); remove it before `libnfc`, which it needs.

```sh
# on the QNX target, as root
apk add libnfc libnfc-dev
apk add qnx-test-libnfc && /usr/local/bin/qnx-port-tests/test_libnfc    # its on-target test, from tests-8.0.6-<arch>-l
apk del libnfc libnfc-dev qnx-test-libnfc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libnfc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libnfc.list
rm var/lib/manual/libnfc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libnfc` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b libnfc-1.8.0 --recurse-submodules --shallow-submodules \
    https://github.com/nfc-tools/libnfc.git src/libnfc
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libnfc < ports/libnfc/patches/0001-qnx-serial-device-names.patch
```

**[`0001-qnx-serial-device-names.patch`](patches/0001-qnx-serial-device-names.patch)** — QNX serial device names

> The table of serial device names has no entry for QNX and the build stops at
> "Can't determine serial string for your system". QNX's serial devices are
> /dev/ser<N> and, for USB serial adapters, /dev/serusb<N>.

Touches: `libnfc/buses/uart.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libnfc -B build/$QNX_ARCH/libnfc -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DLIBNFC_DRIVER_ACR122_USB=OFF \
      -DLIBNFC_DRIVER_PN53X_USB=OFF \
      -DLIBNFC_DRIVER_PN532_I2C=OFF \
      -DLIBNFC_DRIVER_PN532_SPI=OFF
cmake --build build/$QNX_ARCH/libnfc -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libnfc
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libnfc: NFC reader library and its nfc-* programs.
- Readers on a serial line (PN532 UART, ACR122S, ARYGON) are built. The two USB drivers (ACR122 USB, PN53x USB) need the old libusb 0.1 API, which is not ported, and are off; PC/SC is off as upstream has it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libnfc`.

### 5. What it installs

52 files under `/usr/local`: 3 shared-library entries, 21 programs, 3 headers.

```
/usr/local/lib/libnfc.so
/usr/local/lib/libnfc.so.6
/usr/local/lib/libnfc.so.6.0.0
/usr/local/bin/nfc-anticol
/usr/local/bin/nfc-barcode
/usr/local/bin/nfc-dep-initiator
/usr/local/bin/nfc-dep-target
/usr/local/bin/nfc-emulate-forum-tag2
/usr/local/bin/nfc-emulate-forum-tag4
/usr/local/bin/nfc-emulate-tag
/usr/local/bin/nfc-emulate-uid
/usr/local/bin/nfc-jewel
/usr/local/bin/nfc-list
/usr/local/bin/nfc-mfclassic
/usr/local/bin/nfc-mfsetuid
/usr/local/bin/nfc-mfultralight
...
```

The complete list is `stage/<arch>/.manifest/libnfc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libnfc
ls dists/8.0/*/ | grep '^libnfc-'
```

This writes `libnfc-<ver>-r0.tar.gz` (run time) and `libnfc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libnfc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libnfc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libnfc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libnfc`](../../tests/src/) links libnfc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libnfc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libnfc
/usr/local/bin/qnx-port-tests/test_libnfc
```

```
== libnfc ==
  ok   ...
PASS libnfc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libnfc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libnfc`](../../tests/src/) -- a program linked against libnfc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - a context is created
   - listing the readers returns
   - the CRC_A of the HLTA command 50 00 is 57 CD
   - crc_append writes the same two bytes

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnfc 1.8.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/libnfc-1.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnfc 1.8.0-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/libnfc-1.8.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnfc 1.8.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libnfc-1.8.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnfc 1.8.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/libnfc-1.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnfc 1.8.0-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/libnfc-1.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnfc 1.8.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libnfc-1.8.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.8.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libnfc=<version>`), sources in `ported/libnfc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libnfc`; port one with `scripts/port-update libnfc`.

<details><summary>recipe.sh</summary>

```bash
# libnfc: NFC reader library and its nfc-* programs.
VERSION=1.8.0; GIT=https://github.com/nfc-tools/libnfc.git; REF=libnfc-1.8.0
# Readers on a serial line (PN532 UART, ACR122S, ARYGON) are built. The two USB drivers
# (ACR122 USB, PN53x USB) need the old libusb 0.1 API, which is not ported, and are off;
# PC/SC is off as upstream has it.
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DLIBNFC_DRIVER_ACR122_USB=OFF -DLIBNFC_DRIVER_PN53X_USB=OFF -DLIBNFC_DRIVER_PN532_I2C=OFF -DLIBNFC_DRIVER_PN532_SPI=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
