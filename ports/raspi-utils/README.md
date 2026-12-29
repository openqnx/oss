# raspi-utils 0-git-20261222

> Raspberry Pi tools for the Raspberry Pi 5 on QNX: vcgencmd and vcmailbox (VideoCore firmware queries: temperature, voltages, clocks, throttling, board revision) and pinctrl (the RP1 header GPIOs)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/raspberrypi/utils.git |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_raspi_utils`](../../tests/src/) |

## Install and remove on a target

Not published as a package yet: build it as below, then `scripts/qnxpkg` makes `raspi-utils` and `raspi-utils-dev`, which install and remove like every other package ([INSTALL.md](../../INSTALL.md), [docs/packages.md](../../docs/packages.md)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild raspi-utils` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/raspberrypi/utils.git src/raspi-utils
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/raspi-utils < ports/raspi-utils/patches/0001-usage-without-the-mailbox-device.patch
patch -p1 -d src/raspi-utils < ports/raspi-utils/patches/0002-qnx-videocore-mailbox-backend.patch
patch -p1 -d src/raspi-utils < ports/raspi-utils/patches/0003-qnx-pinctrl-rp1-without-device-tree.patch
patch -p1 -d src/raspi-utils < ports/raspi-utils/patches/0004-qnx-build-the-ported-tools.patch
```

**[`0001-usage-without-the-mailbox-device.patch`](patches/0001-usage-without-the-mailbox-device.patch)** — vcgencmd, vcmailbox: print the usage without opening the mailbox

> Both tools open the mailbox device first and only then look at their
> arguments, so called without arguments on a machine that has no VideoCore
> mailbox (or by a user who may not open it) they end with "Can't open
> device file" instead of the usage text. The usage does not need the
> device: check the arguments first.

Touches: `vcgencmd/vcgencmd.c`, `vcmailbox/vcmailbox.c` · Upstream status: Pending

**[`0002-qnx-videocore-mailbox-backend.patch`](patches/0002-qnx-videocore-mailbox-backend.patch)** — QNX: the VideoCore mailbox without /dev/vcio

> vcgencmd and vcmailbox send their property messages with
> ioctl(IOCTL_MBOX_PROPERTY) on /dev/vcio, the device of Linux's
> raspberrypi firmware driver. QNX's BSP for the Raspberry Pi 5 has no
> mailbox driver or resource manager: its own mbox-bcm utility maps the
> mailbox registers and exchanges the message itself, and a QNX ioctl()
> could not carry the request anyway (it passes the 8 bytes of the pointer,
> not the buffer behind it).
>
> qnx/vcio_qnx.c does the same for these tools: it maps the BCM2712's
> mailbox (mmap_device_memory), takes a physically contiguous, uncached
> message buffer below 1 GiB from the typed memory the BSP's startup
> provides ("below1G"; the firmware addresses 1 GiB), posts the buffer's
> address on the property channel and waits for the firmware to send it
> back. The protocol is the documented one (raspberrypi/firmware wiki,
> "Mailboxes" and "Mailbox property interface"). The return value follows
> Linux's ioctl: 0 on "request successful", -1 with the answer still copied
> back otherwise.
>
> Without a driver nothing arbitrates the mailbox between processes, so the
> tools serialise their exchanges with a named semaphore. It is only opened
> on a machine whose name says it is a Raspberry Pi 5 family board (as the
> BSP's startup sets it), so that the address is never touched elsewhere;
> on other machines the tools say why they cannot work.
>
> Mapping device memory needs root.

Touches: `vcgencmd/CMakeLists.txt`, `vcgencmd/vcgencmd.c`, `vcmailbox/CMakeLists.txt`, `vcmailbox/vcmailbox.c`, `qnx/vcio_qnx.c`, `qnx/vcio_qnx.h` · Upstream status: QNX-specific

**[`0003-qnx-pinctrl-rp1-without-device-tree.patch`](patches/0003-qnx-pinctrl-rp1-without-device-tree.patch)** — QNX: pinctrl finds the RP1 without a device tree

> gpiolib finds the GPIO chips in the device tree the Linux kernel exports
> (/sys/firmware/devicetree/base, /sys/bus/gpio/devices) and maps their
> registers through /dev/gpiomem<n> or /dev/mem. QNX has none of these: it
> does not keep the device tree at run time, and device registers are mapped
> by physical address with mmap_device_memory().
>
> On QNX, when the scans find nothing, the chip is taken from a small table
> instead: a board the BSP's startup names RaspberryPi5, RaspberryPiCM5,
> RaspberryPi500 or RaspberryPiCM5Lite has an RP1 whose GPIO block is at
> 0x1f000d0000 (the "rp1" chip, 54 GPIOs, the 40-pin header on its first
> bank). For the Raspberry Pi 5 the gpio-line-names of its device tree are
> supplied too, so that the output reads as on Raspberry Pi OS
> ("ID_SDA/GPIO0", "FAN_PWM", ...); the header pin numbers (-p, -P) come
> from gpiolib's own table for the rp1 chip, as on Linux.
>
> The SoC's own GPIO chips (brcmstb, bcm2712 pinctrl) are not in the table:
> their layout differs between the BCM2712 steppings and is read from the
> device tree on Linux; the BSP's gpio-bcm and gpio-aon-bcm utilities show
> them. "pinctrl -c <chip> funcs" needs no hardware and works for every
> chip on any machine.
>
> gpiochip_firmware.c (the firmware's expander GPIOs of older boards, not
> used here) is still compiled: it returns Linux's EREMOTEIO, which QNX's
> errno.h does not have, so that is defined as EIO.
>
> Mapping device memory needs root.

Touches: `pinctrl/gpiochip_firmware.c`, `pinctrl/gpiolib.c` · Upstream status: QNX-specific

**[`0004-qnx-build-the-ported-tools.patch`](patches/0004-qnx-build-the-ported-tools.patch)** — QNX: build the tools that have a QNX backend

> The top-level CMakeLists.txt adds every tool. Most of them are built on
> Linux kernel interfaces QNX has no counterpart for -- the run-time device
> tree and configfs overlays (dtoverlay, dtparam, dtmerge, ovmerge,
> overlaycheck), the VCHIQ log (vclog), the firmware's OTP/EEPROM and crypto
> devices (otpset, rpieepromab, rpifwcrypto, rpi-manufacture-info,
> rpi-pmic), the PIO driver (piolib), DRM statistics (rpi-gpu-usage) -- or
> are scripts around Linux commands (raspinfo, kdtc, otamaker, eeptools).
> On QNX only pinctrl, vcgencmd and vcmailbox are added.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/raspi-utils -B build/$QNX_ARCH/raspi-utils -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=OFF
cmake --build build/$QNX_ARCH/raspi-utils -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/raspi-utils
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- raspi-utils: Raspberry Pi's own command line tools (the raspi-utils packages of Raspberry Pi OS), the three that have a meaning on QNX: vcgencmd    ask the VideoCore firmware: measure_temp, measure_volts, measure_clock arm, get_throttled, get_config, version, otp_dump, commands ... (the "gencmd" property) vcmailbox   send a raw property message: `vcmailbox 0x00010002 4 0 0` is the board revision (man 7 vcmailbox, raspirev, raspiotp) pinctrl     show and set the GPIOs of the RP1 (the 40-pin header): `pinctrl get`, `pinctrl -p`, `pinctrl set 17 op dh`, `pinctrl funcs 2`, `pinctrl poll 4` for the Raspberry Pi 5 (Compute Module 5, Pi 500) running QNX. On Linux they go through kernel drivers (/dev/vcio, /dev/gpiomem, the device tree in /sys); the QNX BSP has none of these, and the patches make the tools reach the hardware the way the BSP's own mbox-bcm and gpio-rp1 utilities do: the mailbox and the RP1 registers mapped with mmap_device_memory() (patches/0002, 0003). They must run as root, and they refuse to start on a machine that is not such a board. Not built (patches/0004): the device tree tools (dtoverlay, dtparam, dtmerge, ovmerge, overlaycheck -- QNX has no run-time device tree; the firmware applies config.txt at boot), vclog, otpset, rpieepromab, rpifwcrypto, rpi-pmic, piolib, rpi-gpu-usage, and the scripts raspinfo, kdtc, otamaker and eeptools. Upstream has no release and no tag (Raspberry Pi OS versions its packages by date): the source is pinned to a commit and the version is its date.
- The hardware is the BCM2712 and its RP1.
- pinctrl's gpiolib is linked into it: the install rules place an archive only, so a shared libgpiolib would not be installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH raspi-utils`.

### 5. What it installs

12 files under `/usr/local`, 3 programs, 1 headers.

```
/usr/local/bin/pinctrl
/usr/local/bin/vcgencmd
/usr/local/bin/vcmailbox
```

The complete list is `stage/<arch>/.manifest/raspi-utils` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa raspi-utils
ls dists/8.0/*/ | grep '^raspi-utils-'
```

This writes `raspi-utils-<ver>-r0.tar.gz` (run time) and `raspi-utils-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add raspi-utils
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/raspi-utils-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/raspi-utils-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_raspi_utils`](../../tests/src/) links raspi-utils the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-raspi-utils`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-raspi-utils
/usr/local/bin/qnx-port-tests/test_raspi_utils
```

```
== raspi-utils ==
  ok   ...
PASS raspi-utils
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_raspi_utils` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_raspi_utils`](../../tests/src/) -- a program linked against raspi-utils the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - vcgencmd without arguments: usage, rc 0
   - vcmailbox without arguments: usage, rc 1
   - pinctrl -h: commands, options and examples
   - pinctrl -c rp1 funcs: 54 GPIOs
   - GPIO2: SPI0_CE3, DPI_VSYNC, CTS1, SDA1 (a3), IR_RX0, SYS_RIO02 (a5) ...
   - pinctrl -c rp1 funcs 45: PWM1_CHAN3 on a0 (the fan)
   - a GPIO list (2,17-18) prints 3
   - pinctrl -c … funcs: … GPIOs
   - an unknown chip name: \
   - pinctrl -c rp1 get 2 is refused: a chip named with -c is not mapped (rc …)
   - bash completions installed
   - vcgencmd measure_temp here: \
   - vcmailbox here: \
   - pinctrl get here: \
   - vcgencmd as a user: \
   - vcgencmd measure_temp: …
   - vcgencmd get_throttled: …
   - vcgencmd measure_volts: …
   - vcgencmd measure_clock arm: …
   - vcgencmd version: …, …
   - vcgencmd commands lists measure_temp and get_throttled
   - an unknown gencmd is answered with an error: … (rc …)
   - vcmailbox 0x00010002 (board revision): …, new style, processor BCM2712
   - vcmailbox 0x00030006 (temperature): … C, within 5 C of vcgencmd's …
   - qnx-sensors' SoC temperature … C is within 8 C of the firmware's …
   - ... and 14 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | raspi-utils 0_git20261222-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/raspi-utils-0_git20261222-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0-git-20261222**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add raspi-utils=<version>`), sources in `ported/raspi-utils/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates raspi-utils`; port one with `scripts/port-update raspi-utils`.

<details><summary>recipe.sh</summary>

```bash
# raspi-utils: Raspberry Pi's own command line tools (the raspi-utils
# packages of Raspberry Pi OS), the three that have a meaning on QNX:
#
#   vcgencmd    ask the VideoCore firmware: measure_temp, measure_volts,
#               measure_clock arm, get_throttled, get_config, version,
#               otp_dump, commands ... (the "gencmd" property)
#   vcmailbox   send a raw property message: `vcmailbox 0x00010002 4 0 0`
#               is the board revision (man 7 vcmailbox, raspirev, raspiotp)
#   pinctrl     show and set the GPIOs of the RP1 (the 40-pin header):
#               `pinctrl get`, `pinctrl -p`, `pinctrl set 17 op dh`,
#               `pinctrl funcs 2`, `pinctrl poll 4`
#
# for the Raspberry Pi 5 (Compute Module 5, Pi 500) running QNX. On Linux
# they go through kernel drivers (/dev/vcio, /dev/gpiomem, the device tree
# in /sys); the QNX BSP has none of these, and the patches make the tools
# reach the hardware the way the BSP's own mbox-bcm and gpio-rp1 utilities
# do: the mailbox and the RP1 registers mapped with mmap_device_memory()
# (patches/0002, 0003). They must run as root, and they refuse to start on
# a machine that is not such a board.
#
# Not built (patches/0004): the device tree tools (dtoverlay, dtparam,
# dtmerge, ovmerge, overlaycheck -- QNX has no run-time device tree; the
# firmware applies config.txt at boot), vclog, otpset, rpieepromab,
# rpifwcrypto, rpi-pmic, piolib, rpi-gpu-usage, and the scripts raspinfo,
# kdtc, otamaker and eeptools.
#
# Upstream has no release and no tag (Raspberry Pi OS versions its packages
# by date): the source is pinned to a commit and the version is its date.
VERSION=0-git-20261222; GIT=https://github.com/raspberrypi/utils.git; COMMIT=c766eb31efe79da8ad9043ca058351f3811f0382
# The hardware is the BCM2712 and its RP1.
ARCHES_SUPPORTED="aarch64le"
# pinctrl's gpiolib is linked into it: the install rules place an archive
# only, so a shared libgpiolib would not be installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
