# dfu-util 0.11

> dfu-util: USB device firmware upgrade (DFU) programmer

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://downloads.sourceforge.net/project/dfu-util/dfu-util-0.11.tar.gz |
| SHA-256 | `b4b53ba21a82ef7e3d4c47df2952adf5fa494f499b6b0b57c58c5d04ae8ff19e` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libusb`](../libusb/) |
| Run-time dependencies | [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_dfu_util`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `dfu-util` (programs, shared libraries, run-time data) and `dfu-util-dev` (headers, pkg-config/CMake files, static libraries; needs `dfu-util`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`dfu-util`](https://openqnx.github.io/oss/package/x86_64/dfu-util.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dfu-util.html)) · [`dfu-util-dev`](https://openqnx.github.io/oss/package/x86_64/dfu-util-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dfu-util-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add dfu-util` (dependencies come along); one version: `apk add dfu-util=<version>` | `apk del dfu-util` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install dfu-util` (dependencies first) | `oss-get remove dfu-util` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`dfu-util-dev` the same way, by its own name (`apk add dfu-util-dev`, `oss-get install dfu-util-dev`, by hand with its own file and list `dfu-util-dev.list`); remove it before `dfu-util`, which it needs.

```sh
# on the QNX target, as root
apk add dfu-util dfu-util-dev
apk add qnx-test-dfu-util && /usr/local/bin/qnx-port-tests/test_dfu_util    # its on-target test, from tests-8.0.6-<arch>
apk del dfu-util dfu-util-dev qnx-test-dfu-util
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/dfu-util.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/dfu-util.list
rm var/lib/manual/dfu-util.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild dfu-util` performs exactly the same steps (2–5) in one command.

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
URL=https://downloads.sourceforge.net/project/dfu-util/dfu-util-0.11.tar.gz
mkdir -p dist src/dfu-util
curl -fL -o dist/$(basename $URL) $URL
echo "b4b53ba21a82ef7e3d4c47df2952adf5fa494f499b6b0b57c58c5d04ae8ff19e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/dfu-util --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/dfu-util; B=build/$QNX_ARCH/dfu-util; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/dfu-util/COPYING"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- dfu-util: loads firmware into devices in USB DFU mode and reads it back ("dfu-util -l", "dfu-util -a 0 -D firmware.bin"), STM32's DfuSe included; dfu-suffix and dfu-prefix check and write the DFU file suffix and prefixes.
- The devices are found through libusb's QNX backend (io-usb-otg). It has no device reset ("dfu-util -R", and the way from run-time to DFU mode of devices that wait for a reset): dfu-util then says so and the device has to be plugged in again.
- A run test, which cannot run in a cross build; QNX's memcmp() is correct.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH dfu-util`.

### 5. What it installs

7 files under `/usr/local`, 3 programs.

```
/usr/local/bin/dfu-prefix
/usr/local/bin/dfu-suffix
/usr/local/bin/dfu-util
```

The complete list is `stage/<arch>/.manifest/dfu-util` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa dfu-util
ls dists/8.0/*/ | grep '^dfu-util-'
```

This writes `dfu-util-<ver>-r0.tar.gz` (run time) and `dfu-util-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add dfu-util
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/dfu-util-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/dfu-util-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_dfu_util`](../../tests/src/) links dfu-util the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-dfu-util`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-dfu-util
/usr/local/bin/qnx-port-tests/test_dfu_util
```

```
== dfu-util ==
  ok   ...
PASS dfu-util
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_dfu_util` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_dfu_util`](../../tests/src/) -- a program linked against dfu-util the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: 0.11
   - --help
   - suffix added: 25 + 16 bytes
   - device 0200, product df11, vendor 0483, DFU 0100, UFD, length 16
   - dfu-suffix -c accepts it
   - a changed byte: refused (exit …)
   - dfu-suffix -D: the original file
   - dfu-prefix: 8 bytes of TI Stellaris prefix
   - dfu-util -l: exit …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dfu-util 0.11-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/dfu-util-0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dfu-util 0.11-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/dfu-util-0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dfu-util 0.11-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/dfu-util-0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dfu-util 0.11-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/dfu-util-0.11-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.11**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add dfu-util=<version>`), sources in `ported/dfu-util/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates dfu-util`; port one with `scripts/port-update dfu-util`.

<details><summary>recipe.sh</summary>

```bash
# dfu-util: loads firmware into devices in USB DFU mode and reads it back
# ("dfu-util -l", "dfu-util -a 0 -D firmware.bin"), STM32's DfuSe included;
# dfu-suffix and dfu-prefix check and write the DFU file suffix and prefixes.
VERSION=0.11
TARBALL=https://downloads.sourceforge.net/project/dfu-util/dfu-util-0.11.tar.gz
SHA256=b4b53ba21a82ef7e3d4c47df2952adf5fa494f499b6b0b57c58c5d04ae8ff19e
# The devices are found through libusb's QNX backend (io-usb-otg). It has no
# device reset ("dfu-util -R", and the way from run-time to DFU mode of devices
# that wait for a reset): dfu-util then says so and the device has to be
# plugged in again.
DEPS="libusb"
BUILDSYS=autotools
# A run test, which cannot run in a cross build; QNX's memcmp() is correct.
CONF_ENV=( ac_cv_func_memcmp_working=yes )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/dfu-util/COPYING"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
