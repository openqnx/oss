# usbutils 020

> lsusb and usbhid-dump: list USB devices and decode their descriptors

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gregkh/usbutils.git (tag `v020`) |
| Build system | Meson |
| QNX patches | 4 |
| Build dependencies | [`libusb`](../libusb/) [`libiconv`](../libiconv/) |
| Run-time dependencies | [`libiconv`](../libiconv/) [`libusb`](../libusb/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_usbutils`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `usbutils` (programs, shared libraries, run-time data) and `usbutils-dev` (headers, pkg-config/CMake files, static libraries; needs `usbutils`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`usbutils`](https://openqnx.github.io/oss/package/x86_64/usbutils.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/usbutils.html)) · [`usbutils-dev`](https://openqnx.github.io/oss/package/x86_64/usbutils-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/usbutils-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add usbutils` (dependencies come along); one version: `apk add usbutils=<version>` | `apk del usbutils` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install usbutils` (dependencies first) | `oss-get remove usbutils` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`usbutils-dev` the same way, by its own name (`apk add usbutils-dev`, `oss-get install usbutils-dev`, by hand with its own file and list `usbutils-dev.list`); remove it before `usbutils`, which it needs.

```sh
# on the QNX target, as root
apk add usbutils usbutils-dev
apk add qnx-test-usbutils && /usr/local/bin/qnx-port-tests/test_usbutils    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del usbutils usbutils-dev qnx-test-usbutils
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/usbutils.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/usbutils.list
rm var/lib/manual/usbutils.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild usbutils` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libusb libiconv
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v020 --recurse-submodules --shallow-submodules \
    https://github.com/gregkh/usbutils.git src/usbutils
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/usbutils < ports/usbutils/patches/0001-names-from-usb-ids-without-udev.patch
patch -p1 -d src/usbutils < ports/usbutils/patches/0002-build-without-linux-sysfs-and-usbfs.patch
patch -p1 -d src/usbutils < ports/usbutils/patches/0003-device-strings-from-the-device.patch
patch -p1 -d src/usbutils < ports/usbutils/patches/0004-report-device-list-error.patch
```

**[`0001-names-from-usb-ids-without-udev.patch`](patches/0001-names-from-usb-ids-without-udev.patch)** — Read the names from usb.ids where there is no udev.

> lsusb takes the names of vendors, products, classes, subclasses and protocols
> from the udev hardware database (libudev). QNX has no udev, and the build
> stops at the missing libudev dependency.
>
> libudev is now optional (-Dudev=). Without it names.c reads usb.ids, the file
> the hardware database is generated from, so the names are the same ones:
> <datadir>/hwdata/usb.ids by default (-Dusb_ids= names another file, and the
> environment variable USB_IDS overrides it at run time). When the file cannot
> be read lsusb says so once and lists the devices by their numbers.

Touches: `meson.build`, `meson_options.txt`, `names.c` · Upstream status: QNX-specific

**[`0002-build-without-linux-sysfs-and-usbfs.patch`](patches/0002-build-without-linux-sysfs-and-usbfs.patch)** — Build where there is no Linux sysfs or usbfs.

> - sysfs.c includes <linux/limits.h> for PATH_MAX; <limits.h> has it everywhere.
> - usbreset uses the Linux usbfs ioctls, and usb-devices and lsusb.py only read
>   the Linux sysfs: they are built and installed on Linux only.
> - iconv() is not in the C library on QNX: the build asks for the iconv
>   dependency, which finds it in the C library or in libiconv.
> - QNX has no SA_RESTART (the kernel does not restart calls). usbhid-dump used
>   it for its pause/resume signals only; its event loop already handles an
>   interrupted wait.
> - usbhid-dump stopped when libusb_detach_kernel_driver() answered "not
>   supported". Where libusb cannot unbind a driver there is none to unbind
>   through it, so this is treated like "no driver bound".

Touches: `meson.build`, `sysfs.c`, `usbhid-dump/iface.c`, `usbhid-dump/usbhid-dump.c` · Upstream status: QNX-specific

**[`0003-device-strings-from-the-device.patch`](patches/0003-device-strings-from-the-device.patch)** — Read the device strings from the device when sysfs does not have them.

> lsusb takes the strings of a device from the Linux sysfs: the manufacturer,
> product and serial number lines of "lsusb -v", and the names in the list for
> a device that the name database does not know. Where there is no sysfs the
> three lines were always empty and an unknown device was listed with empty
> names.
>
> - "lsusb -v": a string that sysfs did not give is read from the opened
>   device, the way lsusb already reads the configuration and interface strings.
> - The list: on systems other than Linux, a vendor or product that usb.ids
>   does not have is read from the device's string descriptors; "[unknown]" is
>   printed when the device has none or cannot be opened. Devices that usb.ids
>   knows are not opened.

Touches: `lsusb.c`, `names.c` · Upstream status: QNX-specific

**[`0004-report-device-list-error.patch`](patches/0004-report-device-list-error.patch)** — Say why the list of devices could not be made.

> When libusb_get_device_list() fails lsusb exits with status 1 and prints
> nothing, exactly as when no device matches. On QNX one possible reason is
> that the user may not open the USB manager; the libusb error is now printed.

Touches: `lsusb.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/usbutils src/usbutils \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dudev=disabled
ninja -C build/$QNX_ARCH/usbutils
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/usbutils install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- usbutils: lsusb lists the USB devices with their names ("lsusb") and decodes their descriptors ("lsusb -v", "lsusb -d vendor:product", "lsusb -s bus:dev"); usbhid-dump prints the report descriptors and reports of HID interfaces.
- libusb finds the devices through the QNX USB stack (io-usb-otg); iconv turns the UTF-16 strings of the devices into the locale's encoding. What libusb does not report on QNX is missing here too: a device that another driver has attached is not listed, and "lsusb -v" gives the negotiated speed as "Unknown".
- The names of vendors, products and classes are read from hwdata's usb.ids: QNX has no udev hardware database (patch 0001).
- Left out, because they only work on Linux: usb-devices and lsusb.py (they read the Linux sysfs) and usbreset (usbfs ioctls). "lsusb -t" is built but needs the Linux sysfs too: it reports that /sys/bus/usb/devices is missing.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH usbutils`.

### 5. What it installs

4 files under `/usr/local`, 2 programs.

```
/usr/local/bin/lsusb
/usr/local/bin/usbhid-dump
```

The complete list is `stage/<arch>/.manifest/usbutils` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa usbutils
ls dists/8.0/*/ | grep '^usbutils-'
```

This writes `usbutils-<ver>-r0.tar.gz` (run time) and `usbutils-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add usbutils
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/usbutils-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/usbutils-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_usbutils`](../../tests/src/) links usbutils the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-usbutils`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-usbutils
/usr/local/bin/qnx-port-tests/test_usbutils
```

```
== usbutils ==
  ok   ...
PASS usbutils
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_usbutils` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_usbutils`](../../tests/src/) -- a program linked against usbutils the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - lsusb --version
   - lsusb --help
   - unknown option: usage, status 1
   - usbhid-dump --version
   - usbhid-dump --help
   - usb.ids is installed
   - no USB manager: empty list, status 1
   - usbhid-dump without a USB manager
   - missing usb.ids is reported
   - lsusb -t ends normally (status …)
   - lsusb ends cleanly without devices (status …)
   - … devices
   - every line has the list format
   - no device number 0
   - names of … device(s) = usb.ids
   - -s bus:device selects one
   - -d vendor:product
   - no match: status 1
   - -v: device descriptor
   - -v: configuration and interface

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbutils 020-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/usbutils-020-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usbutils 020-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/usbutils-020-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **020**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add usbutils=<version>`), sources in `ported/usbutils/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates usbutils`; port one with `scripts/port-update usbutils`.

<details><summary>recipe.sh</summary>

```bash
# usbutils: lsusb lists the USB devices with their names ("lsusb") and decodes
# their descriptors ("lsusb -v", "lsusb -d vendor:product", "lsusb -s bus:dev");
# usbhid-dump prints the report descriptors and reports of HID interfaces.
VERSION=020; GIT=https://github.com/gregkh/usbutils.git; REF=v020
BUILDSYS=meson
# libusb finds the devices through the QNX USB stack (io-usb-otg); iconv turns
# the UTF-16 strings of the devices into the locale's encoding. What libusb
# does not report on QNX is missing here too: a device that another driver
# has attached is not listed, and "lsusb -v" gives the negotiated speed as
# "Unknown".
DEPS="libusb libiconv"
# The names of vendors, products and classes are read from hwdata's usb.ids:
# QNX has no udev hardware database (patch 0001).
RUNTIME_DEPS="hwdata"
# Left out, because they only work on Linux: usb-devices and lsusb.py (they
# read the Linux sysfs) and usbreset (usbfs ioctls). "lsusb -t" is built but
# needs the Linux sysfs too: it reports that /sys/bus/usb/devices is missing.
MESON_ARGS_EXTRA=( -Dudev=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
