# i2c-tools 4.4

> i2cdetect, i2cget, i2cset, i2cdump, i2ctransfer and libi2c: I2C/SMBus devices from the command line

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://mirrors.edge.kernel.org/pub/software/utils/i2c-tools/i2c-tools-4.4.tar.xz |
| SHA-256 | `8b15f0a880ab87280c40cfd7235cfff28134bf14d5646c07518b1ff6642a2473` |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_i2c_tools`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `i2c-tools` (programs, shared libraries, run-time data) and `i2c-tools-dev` (headers, pkg-config/CMake files, static libraries; needs `i2c-tools`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`i2c-tools`](https://openqnx.github.io/oss/package/x86_64/i2c-tools.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/i2c-tools.html)) · [`i2c-tools-dev`](https://openqnx.github.io/oss/package/x86_64/i2c-tools-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/i2c-tools-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add i2c-tools` (dependencies come along); one version: `apk add i2c-tools=<version>` | `apk del i2c-tools` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install i2c-tools` (dependencies first) | `oss-get remove i2c-tools` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`i2c-tools-dev` the same way, by its own name (`apk add i2c-tools-dev`, `oss-get install i2c-tools-dev`, by hand with its own file and list `i2c-tools-dev.list`); remove it before `i2c-tools`, which it needs.

```sh
# on the QNX target, as root
apk add i2c-tools i2c-tools-dev
apk add qnx-test-i2c-tools && /usr/local/bin/qnx-port-tests/test_i2c_tools    # its on-target test, from tests-8.0.6-<arch>
apk del i2c-tools i2c-tools-dev qnx-test-i2c-tools
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/i2c-tools.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/i2c-tools.list
rm var/lib/manual/i2c-tools.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild i2c-tools` performs exactly the same steps (2–5) in one command.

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
URL=https://mirrors.edge.kernel.org/pub/software/utils/i2c-tools/i2c-tools-4.4.tar.xz
mkdir -p dist src/i2c-tools
curl -fL -o dist/$(basename $URL) $URL
echo "8b15f0a880ab87280c40cfd7235cfff28134bf14d5646c07518b1ff6642a2473  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/i2c-tools --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/i2c-tools < ports/i2c-tools/patches/0001-qnx-i2c-dev-on-devctl.patch
patch -p1 -d src/i2c-tools < ports/i2c-tools/patches/0002-qnx-bus-list-and-device-files.patch
patch -p1 -d src/i2c-tools < ports/i2c-tools/patches/0003-qnx-i2cdetect-receive-byte-probe.patch
```

**[`0001-qnx-i2c-dev-on-devctl.patch`](patches/0001-qnx-i2c-dev-on-devctl.patch)** — QNX: carry the i2c-dev requests out with the I2C devctl() commands

> The library and the tools are written against the i2c-dev character devices
> of Linux: ioctl(I2C_SLAVE), ioctl(I2C_FUNCS), ioctl(I2C_SMBUS) and
> ioctl(I2C_RDWR) on /dev/i2c-N, with the definitions of <linux/i2c.h> and
> <linux/i2c-dev.h>. QNX has neither the headers nor the requests. A QNX I2C
> driver is a resource manager (/dev/i2cN) that takes the devctl() commands of
> the public header <hw/i2c.h>; each command names the slave address and
> carries the data behind a small header.
>
> lib/qnx-i2c-dev.c adds i2c_qnx_ioctl(), which takes the i2c-dev requests and
> carries them out with DCMD_I2C_SEND, DCMD_I2C_RECV and DCMD_I2C_SENDRECV
> (write, repeated start, read), so the SMBus functions of the library and the
> tools stay as they are:
>
>  - I2C_SLAVE, I2C_SLAVE_FORCE and I2C_TENBIT are remembered per file
>    descriptor, because the driver keeps no address;
>  - I2C_FUNCS asks the driver (DCMD_I2C_DRIVER_INFO) and reports I2C, the
>    SMBus byte, byte data, word data, process call, block write and I2C block
>    transfers, and 10 bit addresses when the driver has them;
>  - I2C_RDWR sends the messages in their order; a write followed by a read
>    from the same address is one DCMD_I2C_SENDRECV.
>
> Left out of the functionality mask and refused with ENOTSUP, because the
> QNX commands cannot express them: the quick command and any other transfer
> of no bytes (the drivers report it done without a start condition on the
> bus, so it would always "succeed"), the SMBus block read and the block
> process call (the slave gives the length inside the transfer) and packet
> error checking.
>
> include/i2c/qnx-i2c-dev.h (installed on QNX) has the names of the i2c-dev
> interface and the declaration; <i2c/smbus.h> includes it there in place of
> the Linux headers. include/linux/*.h are used for the build only, so that
> the sources of the tools include what they include on Linux; they map
> ioctl() to i2c_qnx_ioctl(). The build takes the new file, the header and two
> more exported symbols with QNX=1; without it nothing changes.

Touches: `include/Module.mk`, `include/i2c/qnx-i2c-dev.h`, `include/i2c/smbus.h`, `include/linux/i2c-dev.h`, `include/linux/i2c.h`, `include/linux/types.h` … · Upstream status: QNX-specific

**[`0002-qnx-bus-list-and-device-files.patch`](patches/0002-qnx-bus-list-and-device-files.patch)** — QNX: find the I2C busses in /dev and open /dev/i2cN

> The tools list the busses from /proc/bus/i2c or sysfs and open /dev/i2c-N
> or /dev/i2c/N. QNX has no /proc/bus or sysfs, and its I2C drivers register
> /dev/i2cN. On QNX the list ("i2cdetect -l", and the lookup of a bus by name)
> is made of the /dev/i2c<number> entries, and bus N is opened as /dev/i2cN.
> A driver has no description to give, so the name of a bus is its device
> file: "i2cdetect -y /dev/i2c1" is the same as "i2cdetect -y 1".

Touches: `tools/i2cbusses.c` · Upstream status: QNX-specific

**[`0003-qnx-i2cdetect-receive-byte-probe.patch`](patches/0003-qnx-i2cdetect-receive-byte-probe.patch)** — QNX: i2cdetect probes with the receive byte command

> By default i2cdetect probes most addresses with the SMBus quick write
> command and only 0x30-0x37 and 0x50-0x5f with a receive byte. The QNX I2C
> drivers have no quick command (a transfer of no bytes is completed without
> anything on the bus), so the default mode would skip every other address and
> show an almost empty table. Where the bus has no quick command but has
> receive byte, the default mode on QNX now probes every address with receive
> byte, as the -r option does, and prints a note saying so. The warning of
> upstream about that command (it can upset write-only devices) applies, and
> the confirmation prompt names the command as before.

Touches: `tools/i2cdetect.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/i2c-tools; B=build/$QNX_ARCH/i2c-tools; mkdir -p $B
```

```bash
do_build() {
  # the make files build in the source tree, which both architectures share
  rm -rf "$B" && cp -a "$S" "$B" && i2c_make all
}
```

```bash
do_install() { i2c_make DESTDIR="$STAGE" install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- i2c-tools: i2cdetect, i2cget, i2cset, i2cdump and i2ctransfer look for the devices on an I2C bus and read and write their registers from the command line ("i2cdetect -y 1", "i2cget -y 1 0x48 0x00 w"); libi2c has the SMBus transfers (i2c_smbus_read_byte_data(), ...) for C programs. Upstream is written for the i2c-dev devices of Linux. On QNX the tools talk to the I2C drivers (/dev/i2cN, e.g. /dev/i2c1 on a Raspberry Pi) with the devctl() commands of <hw/i2c.h>: patch 0001 adds that layer to libi2c under the unchanged API, 0002 finds the busses in /dev. Not available on QNX: the SMBus quick command (i2cdetect probes with receive byte instead, patch 0003), the SMBus block read, the block process call and packet error checking (PEC). The process needs access to the device file (root).
- The project is a set of GNU make files without a configure step. QNX=1 takes the QNX layer into the library (patch 0001). Built: include, lib and tools. Left out, because they only work on Linux: eeprom (decode-dimms and the other Perl scripts read the sysfs files of Linux kernel drivers), stub (the i2c-stub kernel module) and eeprog (block device ioctls of Linux). The Python module (py-smbus) is the python3-smbus component. CFLAGS on the command line replaces the one of the make file, which adds -Wall to it: it is named here to keep the warnings upstream builds with.
- The tools go to sbin, as upstream installs them.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH i2c-tools`.

### 5. What it installs

17 files under `/usr/local`: 3 shared-library entries, 5 programs, 2 headers.

```
/usr/local/lib/libi2c.so
/usr/local/lib/libi2c.so.0
/usr/local/lib/libi2c.so.0.1.1
/usr/local/sbin/i2cdetect
/usr/local/sbin/i2cdump
/usr/local/sbin/i2cget
/usr/local/sbin/i2cset
/usr/local/sbin/i2ctransfer
```

The complete list is `stage/<arch>/.manifest/i2c-tools` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa i2c-tools
ls dists/8.0/*/ | grep '^i2c-tools-'
```

This writes `i2c-tools-<ver>-r0.tar.gz` (run time) and `i2c-tools-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add i2c-tools
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/i2c-tools-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/i2c-tools-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_i2c_tools`](../../tests/src/) links i2c-tools the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-i2c-tools`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-i2c-tools
/usr/local/bin/qnx-port-tests/test_i2c_tools
```

```
== i2c-tools ==
  ok   ...
PASS i2c-tools
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_i2c_tools` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_i2c_tools`](../../tests/src/) -- a program linked against i2c-tools the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - libi2c: I2C_FUNCS fails on a file that is not an I2C driver
   - libi2c: a transfer on such a file returns an error
   - open the bus
   - functions: I2C, byte, byte data, word data, process call, block write, I2C block
   - functions: no quick, PEC, block read, block process call; no 10 bit (this driver has none)
   - a transfer before I2C_SLAVE: -EINVAL, nothing sent
   - I2C_SLAVE 0x80 without I2C_TENBIT: EINVAL
   - I2C_SLAVE 0x50
   - write_i2c_block_data of 32 bytes
   - read_block_data: -ENOTSUP, nothing sent
   - block_process_call: -ENOTSUP, nothing sent
   - write_quick: -ENOTSUP, nothing sent
   - I2C_PEC on: ENOTSUP; off: accepted
   - a device that does not answer: -EIO
   - I2C_RDWR message of no bytes: ENOTSUP, nothing sent
   - i2c_qnx_forget drops the address
   - Python smbus: a device that does not answer raises IOError(EIO)
   - Python smbus: write_quick raises IOError(ENOTSUP)
   - root can register the test bus

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | i2c-tools 4.4-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/i2c-tools-4.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | i2c-tools 4.4-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/i2c-tools-4.4-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add i2c-tools=<version>`), sources in `ported/i2c-tools/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates i2c-tools`; port one with `scripts/port-update i2c-tools`.

<details><summary>recipe.sh</summary>

```bash
# i2c-tools: i2cdetect, i2cget, i2cset, i2cdump and i2ctransfer look for the
# devices on an I2C bus and read and write their registers from the command
# line ("i2cdetect -y 1", "i2cget -y 1 0x48 0x00 w"); libi2c has the SMBus
# transfers (i2c_smbus_read_byte_data(), ...) for C programs.
#
# Upstream is written for the i2c-dev devices of Linux. On QNX the tools talk
# to the I2C drivers (/dev/i2cN, e.g. /dev/i2c1 on a Raspberry Pi) with the
# devctl() commands of <hw/i2c.h>: patch 0001 adds that layer to libi2c
# under the unchanged API, 0002 finds the busses in /dev. Not available on
# QNX: the SMBus quick command (i2cdetect probes with receive byte instead,
# patch 0003), the SMBus block read, the block process call and packet error
# checking (PEC). The process needs access to the device file (root).
VERSION=4.4
TARBALL=https://mirrors.edge.kernel.org/pub/software/utils/i2c-tools/i2c-tools-4.4.tar.xz
SHA256=8b15f0a880ab87280c40cfd7235cfff28134bf14d5646c07518b1ff6642a2473
BUILDSYS=custom
# The project is a set of GNU make files without a configure step. QNX=1
# takes the QNX layer into the library (patch 0001).
# Built: include, lib and tools. Left out, because they only work on Linux:
# eeprom (decode-dimms and the other Perl scripts read the sysfs files of
# Linux kernel drivers), stub (the i2c-stub kernel module) and eeprog
# (block device ioctls of Linux). The Python module (py-smbus) is the
# python3-smbus component.
# CFLAGS on the command line replaces the one of the make file, which adds
# -Wall to it: it is named here to keep the warnings upstream builds with.
i2c_make() {
  make -C "$B" QNX=1 SRCDIRS="include lib tools" \
    CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" AR="$QNX_HOST/usr/bin/$QNX_TRIPLE-ar" \
    CFLAGS="-O2 -Wall -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS" PREFIX="$PREFIX" "$@"
}
do_build() {
  # the make files build in the source tree, which both architectures share
  rm -rf "$B" && cp -a "$S" "$B" && i2c_make all
}
# The tools go to sbin, as upstream installs them.
do_install() { i2c_make DESTDIR="$STAGE" install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
