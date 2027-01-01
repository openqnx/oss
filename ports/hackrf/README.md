# hackrf 2026.01.3

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/greatscottgadgets/hackrf.git (tag `v2026.01.3`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libusb`](../libusb/) [`fftw`](../fftw/) |
| Run-time dependencies | [`fftw`](../fftw/) [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_hackrf`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `hackrf` (programs, shared libraries, run-time data) and `hackrf-dev` (headers, pkg-config/CMake files, static libraries; needs `hackrf`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`hackrf`](https://openqnx.github.io/oss/package/x86_64/hackrf.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hackrf.html)) · [`hackrf-dev`](https://openqnx.github.io/oss/package/x86_64/hackrf-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hackrf-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add hackrf` (dependencies come along); one version: `apk add hackrf=<version>` | `apk del hackrf` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install hackrf` (dependencies first) | `oss-get remove hackrf` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`hackrf-dev` the same way, by its own name (`apk add hackrf-dev`, `oss-get install hackrf-dev`, by hand with its own file and list `hackrf-dev.list`); remove it before `hackrf`, which it needs.

```sh
# on the QNX target, as root
apk add hackrf hackrf-dev
apk add qnx-test-hackrf && /usr/local/bin/qnx-port-tests/test_hackrf    # its on-target test, from tests-8.0.6-<arch>
apk del hackrf hackrf-dev qnx-test-hackrf
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/hackrf.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/hackrf.list
rm var/lib/manual/hackrf.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild hackrf` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libusb fftw
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2026.01.3 --recurse-submodules --shallow-submodules \
    https://github.com/greatscottgadgets/hackrf.git src/hackrf
```

The project lives in the `host/` subdirectory of the repository.

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/hackrf/host -B build/$QNX_ARCH/hackrf -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DINSTALL_UDEV_RULES=OFF \
      -DRELEASE=$VERSION
cmake --build build/$QNX_ARCH/hackrf -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/hackrf
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- hackrf: host library and tools (hackrf_info, hackrf_transfer, hackrf_sweep, ...) for the HackRF One SDR. Only the host side (host/: libhackrf + hackrf-tools) is built; the firmware is for the radio's own microcontroller. No udev rules (QNX has no udev).
- RELEASE: the release name the library and tools report (hackrf_info, hackrf_library_release()). Without it CMake asks git and reports the checkout's commit ("git-1cfe7df*") instead of the release.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH hackrf`.

### 5. What it installs

20 files under `/usr/local`: 3 shared-library entries, 9 programs, 1 headers.

```
/usr/local/lib/libhackrf.so
/usr/local/lib/libhackrf.so.0
/usr/local/lib/libhackrf.so.0.9.2
/usr/local/bin/hackrf_biast
/usr/local/bin/hackrf_clock
/usr/local/bin/hackrf_cpldjtag
/usr/local/bin/hackrf_debug
/usr/local/bin/hackrf_info
/usr/local/bin/hackrf_operacake
/usr/local/bin/hackrf_spiflash
/usr/local/bin/hackrf_sweep
/usr/local/bin/hackrf_transfer
```

The complete list is `stage/<arch>/.manifest/hackrf` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa hackrf
ls dists/8.0/*/ | grep '^hackrf-'
```

This writes `hackrf-<ver>-r0.tar.gz` (run time) and `hackrf-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add hackrf
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/hackrf-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/hackrf-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_hackrf`](../../tests/src/) links hackrf the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-hackrf`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-hackrf
/usr/local/bin/qnx-port-tests/test_hackrf
```

```
== hackrf ==
  ok   ...
PASS hackrf
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_hackrf` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_hackrf`](../../tests/src/) -- a program linked against hackrf the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - hackrf_init (libusb context)
   - library version 0.9.2
   - release 2026.01.3
   - error name
   - board id name
   - filter path name
   - filter bw 5 MHz is in the table
   - filter bw 4 MHz rounds down to 3.5 MHz
   - filter bw below the table: 1.75 MHz
   - strictly-below rounding: 3.5 MHz
   - no HackRF on the bus: empty device list
   - hackrf_open: not found
   - hackrf_exit

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hackrf 2026.01.3-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/hackrf-2026.01.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hackrf 2026.01.3-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/hackrf-2026.01.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hackrf 2026.01.3-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/hackrf-2026.01.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hackrf 2026.01.3-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/hackrf-2026.01.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.01.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add hackrf=<version>`), sources in `ported/hackrf/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates hackrf`; port one with `scripts/port-update hackrf`.

<details><summary>recipe.sh</summary>

```bash
# hackrf: host library and tools (hackrf_info, hackrf_transfer, hackrf_sweep, ...) for the HackRF One SDR.
# Only the host side (host/: libhackrf + hackrf-tools) is built; the firmware is for the radio's own
# microcontroller. No udev rules (QNX has no udev).
VERSION=2026.01.3; GIT=https://github.com/greatscottgadgets/hackrf.git; REF=v2026.01.3
DEPS="libusb fftw"
BUILDSYS=cmake
SUBDIR=host
# RELEASE: the release name the library and tools report (hackrf_info,
# hackrf_library_release()). Without it CMake asks git and reports the
# checkout's commit ("git-1cfe7df*") instead of the release.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DINSTALL_UDEV_RULES=OFF -DRELEASE=$VERSION )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
