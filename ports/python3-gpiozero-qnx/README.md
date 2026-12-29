# python3-gpiozero-qnx 1.0

> gpiozero pin factory for the Raspberry Pi 5 on QNX: header GPIOs through the RP1 registers (levels, pulls, edge detection, software PWM), with a register simulator for machines without the board

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-gpiozero`](../python3-gpiozero/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_gpiozero_qnx`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-gpiozero-qnx`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-gpiozero-qnx`](https://openqnx.github.io/oss/package/x86_64/python3-gpiozero-qnx.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-gpiozero-qnx.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-gpiozero-qnx` (dependencies come along); one version: `apk add python3-gpiozero-qnx=<version>` | `apk del python3-gpiozero-qnx` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-gpiozero-qnx` (dependencies first) | `oss-get remove python3-gpiozero-qnx` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-gpiozero-qnx && /usr/local/bin/qnx-port-tests/test_python3_gpiozero_qnx    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-gpiozero-qnx qnx-test-python3-gpiozero-qnx
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-gpiozero-qnx.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-gpiozero-qnx.list
rm var/lib/manual/python3-gpiozero-qnx.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-gpiozero-qnx` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (17 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-gpiozero
```

<details><summary>Full build chain (17)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-colorzero`](../python3-colorzero/) [`python3-gpiozero`](../python3-gpiozero/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/python3-gpiozero-qnx/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-gpiozero-qnx; B=build/$QNX_ARCH/python3-gpiozero-qnx; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gpiozero-qnx: the pin factory gpiozero uses on QNX -- the header pins of a Raspberry Pi 5 (Compute Module 5, Pi 500) from Python: from gpiozero import LED, Button led = LED(17); Button(4).when_pressed = led.toggle Written for this tree (files/, pure Python). On Linux gpiozero reaches the pins through kernel GPIO drivers (gpiochip character devices, /dev/gpiomem, sysfs); the QNX BSP of the Raspberry Pi 5 has no GPIO resource manager -- its own gpio-rp1 utility maps the registers of the RP1 I/O controller with mmap_device_memory() -- and this factory does the same through ctypes: levels, direction, pulls, function select   register accesses (SYS_RIO, pads, IO bank; layout of the RP1 datasheet and of pinctrl) edge detection (when_pressed ...)           a thread samples the input register every millisecond PWM (PWMLED, Servo, Buzzer tones)           software PWM, one thread a pin board information (pinout, pi_info)         the firmware's revision code when raspi-utils' vcmailbox is installed, else made from the machine name and memory It registers as the "qnx" entry point of gpiozero's pin factories (GPIOZERO_PIN_FACTORY=qnx); python3-gpiozero's patches/0001 makes it the default on QNX. QNXFactory(simulate=True), or GPIOZERO_QNX_SIMULATE=1, runs the same code on a model of the registers, on any machine. The process needs the right to map device memory (root). A pin that had an alternate function when it was taken (I2C, SPI, UART set up at boot) gets it back when it is closed. Not done: GPIO interrupts, RP1's hardware PWM, and the SoC's own GPIOs (the BSP's gpio-bcm / gpio-aon-bcm).
- Python modules are imported, not linked: what they need is named here. raspi-utils (vcmailbox) is used when installed, for the exact board revision.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-gpiozero-qnx`.

### 5. What it installs

9 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-gpiozero-qnx` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-gpiozero-qnx
ls dists/8.0/*/ | grep '^python3-gpiozero-qnx-'
```

This writes `python3-gpiozero-qnx-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-gpiozero-qnx
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-gpiozero-qnx-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-gpiozero-qnx-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_gpiozero_qnx`](../../tests/src/) links python3-gpiozero-qnx the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-gpiozero-qnx`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-gpiozero-qnx
/usr/local/bin/qnx-port-tests/test_python3_gpiozero_qnx
```

```
== python3-gpiozero-qnx ==
  ok   ...
PASS python3-gpiozero-qnx
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_gpiozero_qnx` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_gpiozero_qnx`](../../tests/src/) -- a program linked against python3-gpiozero-qnx the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - gpiozero-qnx 1.0 (distribution and module)
   - entry point gpiozero_pin_factories: qnx = gpiozero_qnx:QNXFactory
   - GPIOZERO_PIN_FACTORY=qnx with GPIOZERO_QNX_SIMULATE=1: LED(17) is on a simulated QNXFactory
   - reset state of the 54 GPIOs: no function, pull down, input off, low
   - register offsets: GPIO17 control 0x8c, pad 0x20048; bank 1 and 2 blocks
   - aliases: write 0x5, set 0xa0, clear 0x1, xor 0x6 leave 0xa2
   - a function select enables the pad's input and output
   - an input reads its pull, or what drive() puts on the pin
   - an enabled output wins: the pin reads the output register
   - function \"none\" turns the pad's input and output off
   - simulated board: revision c04170 = Pi 5 Model B, BCM2712, 4096 MB, PCB 1.0
   - header J8: 40 pins, pin 11 GPIO17, pin 3 GPIO2 (pulled up), pin 6 GND
   - pin names: 17, GPIO17, BOARD11 and J8:11 are one pin
   - revision=0xd04170: 8192 MB
   - GPIOZERO_QNX_REVISION=c04180: Compute Module 5
   - memory a little under 8 GiB (the firmware's share) still counts as 8 GiB
   - CM5 / Pi 500 / CM5 Lite types 18 / 19 / 1a
   - an unknown machine name raises PinUnknownPi
   - QNXFactory() on this machine (…): PinUnknownPi, nothing mapped
   - LED(17): function 5 (SYS_RIO), output enabled, pad on, no pull
   - it starts low
   - on() / off() / toggle() set the output register and the pin
   - no other GPIO is driven
   - active_high=False: off is high
   - active_high=False: on is low
   - ... and 56 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpiozero-qnx 1.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-gpiozero-qnx-1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpiozero-qnx 1.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-gpiozero-qnx-1.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-gpiozero-qnx=<version>`), sources in `ported/python3-gpiozero-qnx/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-gpiozero-qnx`; port one with `scripts/port-update python3-gpiozero-qnx`.

<details><summary>recipe.sh</summary>

```bash
# gpiozero-qnx: the pin factory gpiozero uses on QNX -- the header pins of a
# Raspberry Pi 5 (Compute Module 5, Pi 500) from Python:
#
#   from gpiozero import LED, Button
#   led = LED(17); Button(4).when_pressed = led.toggle
#
# Written for this tree (files/, pure Python). On Linux gpiozero reaches the
# pins through kernel GPIO drivers (gpiochip character devices, /dev/gpiomem,
# sysfs); the QNX BSP of the Raspberry Pi 5 has no GPIO resource manager --
# its own gpio-rp1 utility maps the registers of the RP1 I/O controller with
# mmap_device_memory() -- and this factory does the same through ctypes:
#
#   levels, direction, pulls, function select   register accesses (SYS_RIO,
#                                               pads, IO bank; layout of the
#                                               RP1 datasheet and of pinctrl)
#   edge detection (when_pressed ...)           a thread samples the input
#                                               register every millisecond
#   PWM (PWMLED, Servo, Buzzer tones)           software PWM, one thread a pin
#   board information (pinout, pi_info)         the firmware's revision code
#                                               when raspi-utils' vcmailbox
#                                               is installed, else made from
#                                               the machine name and memory
#
# It registers as the "qnx" entry point of gpiozero's pin factories
# (GPIOZERO_PIN_FACTORY=qnx); python3-gpiozero's patches/0001 makes it the
# default on QNX. QNXFactory(simulate=True), or GPIOZERO_QNX_SIMULATE=1,
# runs the same code on a model of the registers, on any machine.
#
# The process needs the right to map device memory (root). A pin that had
# an alternate function when it was taken (I2C, SPI, UART set up at boot)
# gets it back when it is closed. Not done: GPIO interrupts, RP1's hardware
# PWM, and the SoC's own GPIOs (the BSP's gpio-bcm / gpio-aon-bcm).
VERSION=1.0
DEPS="python3 python3-gpiozero"
# Python modules are imported, not linked: what they need is named here.
# raspi-utils (vcmailbox) is used when installed, for the exact board
# revision.
RUNTIME_DEPS="python3 python3-gpiozero"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/python3-gpiozero-qnx/files/." "$SRCROOT/"; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
