# rtl-sdr 2.0.3

> Library and tools turning RTL2832 DVB dongles into SDR receivers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/osmocom/rtl-sdr.git (tag `v2.0.3`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`libusb`](../libusb/) |
| Run-time dependencies | [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_rtl_sdr`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `rtl-sdr` (programs, shared libraries, run-time data) and `rtl-sdr-dev` (headers, pkg-config/CMake files, static libraries; needs `rtl-sdr`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`rtl-sdr`](https://openqnx.github.io/oss/package/x86_64/rtl-sdr.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rtl-sdr.html)) · [`rtl-sdr-dev`](https://openqnx.github.io/oss/package/x86_64/rtl-sdr-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rtl-sdr-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add rtl-sdr` (dependencies come along); one version: `apk add rtl-sdr=<version>` | `apk del rtl-sdr` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install rtl-sdr` (dependencies first) | `oss-get remove rtl-sdr` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`rtl-sdr-dev` the same way, by its own name (`apk add rtl-sdr-dev`, `oss-get install rtl-sdr-dev`, by hand with its own file and list `rtl-sdr-dev.list`); remove it before `rtl-sdr`, which it needs.

```sh
# on the QNX target, as root
apk add rtl-sdr rtl-sdr-dev
apk add qnx-test-rtl-sdr && /usr/local/bin/qnx-port-tests/test_rtl_sdr    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del rtl-sdr rtl-sdr-dev qnx-test-rtl-sdr
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/rtl-sdr.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/rtl-sdr.list
rm var/lib/manual/rtl-sdr.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild rtl-sdr` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libusb
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.0.3 --recurse-submodules --shallow-submodules \
    https://github.com/osmocom/rtl-sdr.git src/rtl-sdr
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/rtl-sdr -B build/$QNX_ARCH/rtl-sdr -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DINSTALL_UDEV_RULES=OFF \
      -DDETACH_KERNEL_DRIVER=OFF
cmake --build build/$QNX_ARCH/rtl-sdr -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/rtl-sdr
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH rtl-sdr`.

### 5. What it installs

19 files under `/usr/local`: 3 shared-library entries, 8 programs, 2 headers.

```
/usr/local/lib/librtlsdr.so
/usr/local/lib/librtlsdr.so.0
/usr/local/lib/librtlsdr.so.2.0.3
/usr/local/bin/rtl_adsb
/usr/local/bin/rtl_biast
/usr/local/bin/rtl_eeprom
/usr/local/bin/rtl_fm
/usr/local/bin/rtl_power
/usr/local/bin/rtl_sdr
/usr/local/bin/rtl_tcp
/usr/local/bin/rtl_test
```

The complete list is `stage/<arch>/.manifest/rtl-sdr` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa rtl-sdr
ls dists/8.0/*/ | grep '^rtl-sdr-'
```

This writes `rtl-sdr-<ver>-r0.tar.gz` (run time) and `rtl-sdr-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add rtl-sdr
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/rtl-sdr-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/rtl-sdr-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_rtl_sdr`](../../tests/src/) links rtl-sdr the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-rtl-sdr`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-rtl-sdr
/usr/local/bin/qnx-port-tests/test_rtl_sdr
```

```
== rtl-sdr ==
  ok   ...
PASS rtl-sdr
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_rtl_sdr` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_rtl_sdr`](../../tests/src/) -- a program linked against rtl-sdr the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - no RTL2832 devices on this target
   - rtlsdr_get_device_name(0) is \"\"
   - rtlsdr_get_device_usb_strings(0): no strings for a missing device
   - get_index_by_serial(NULL) = -1
   - get_index_by_serial: -2 (no devices)
   - rtlsdr_open(0) fails without a device
   - rtlsdr_close(NULL) is rejected
   - set_center_freq(NULL) is rejected
   - rtl_test: \"No supported devices found.\"
   - rtl_test exits 1
   - rtl_eeprom: \"No supported devices found.\"
   - rtl_sdr -h prints its usage
   - rtl_fm: \"No supported devices found.\"

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | rtl-sdr 2.0.2-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/rtl-sdr-2.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | rtl-sdr 2.0.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/rtl-sdr-2.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/rtl-sdr-2.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/rtl-sdr-2.0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.3-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/rtl-sdr-2.0.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.3-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/rtl-sdr-2.0.3-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | rtl-sdr 2.0.2-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/rtl-sdr-2.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | rtl-sdr 2.0.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/rtl-sdr-2.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/rtl-sdr-2.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/rtl-sdr-2.0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.3-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/rtl-sdr-2.0.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rtl-sdr 2.0.3-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/rtl-sdr-2.0.3-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.3**. Kept from earlier: `2.0.2` ([recipe and patches](versions/2.0.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add rtl-sdr=<version>`), sources in `ported/rtl-sdr/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates rtl-sdr`; port one with `scripts/port-update rtl-sdr`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.0.3; GIT=https://github.com/osmocom/rtl-sdr.git; REF=v2.0.3
DEPS="libusb"
CMAKE_ARGS_EXTRA=( -DINSTALL_UDEV_RULES=OFF -DDETACH_KERNEL_DRIVER=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
