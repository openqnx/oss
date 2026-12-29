# python3-gpiozero 2.0.1.post3

> The Raspberry Pi GPIO library for Python: LEDs, buttons, motors, sensors and SPI devices on a pin factory (mock pins everywhere; real pins on QNX with python3-gpiozero-qnx)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/67/63/864a3c36842cf7b05808aadf906763a024a1b13f2a4c8144e3163de91255/gpiozero-2.0.1.post3.tar.gz |
| SHA-256 | `745feab6df463ac2e9de10c67e2dd9f396e668ba4e281e92381d6c460100a8f7` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`python3`](../python3/) [`python3-colorzero`](../python3-colorzero/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_gpiozero`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-gpiozero`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-gpiozero`](https://openqnx.github.io/oss/package/x86_64/python3-gpiozero.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-gpiozero.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-gpiozero` (dependencies come along); one version: `apk add python3-gpiozero=<version>` | `apk del python3-gpiozero` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-gpiozero` (dependencies first) | `oss-get remove python3-gpiozero` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-gpiozero && /usr/local/bin/qnx-port-tests/test_python3_gpiozero    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-gpiozero qnx-test-python3-gpiozero
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-gpiozero.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-gpiozero.list
rm var/lib/manual/python3-gpiozero.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-gpiozero` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (16 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-colorzero
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-colorzero`](../python3-colorzero/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/67/63/864a3c36842cf7b05808aadf906763a024a1b13f2a4c8144e3163de91255/gpiozero-2.0.1.post3.tar.gz
mkdir -p dist src/python3-gpiozero
curl -fL -o dist/$(basename $URL) $URL
echo "745feab6df463ac2e9de10c67e2dd9f396e668ba4e281e92381d6c460100a8f7  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-gpiozero --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-gpiozero < ports/python3-gpiozero/patches/0001-qnx-default-pin-factory.patch
patch -p1 -d src/python3-gpiozero < ports/python3-gpiozero/patches/0002-qnx-cpu-temperature-from-sensorsd.patch
```

**[`0001-qnx-default-pin-factory.patch`](patches/0001-qnx-default-pin-factory.patch)** — QNX: try the gpiozero_qnx pin factory first

> On QNX none of the built-in default pin factories can work: lgpio, RPi.GPIO
> and the native factory are built on Linux kernel interfaces (gpiochip
> character devices, /dev/gpiomem, sysfs GPIO, /proc/device-tree), and pigpio
> on a daemon that needs the same. Without GPIOZERO_PIN_FACTORY every device
> would end in "Unable to load any default pin factory!".
>
> The QNX pin factory lives in a package of its own, gpiozero_qnx (it drives
> the board's GPIO registers, mapped with mmap_device_memory()), and registers
> itself as the "qnx" entry point of the gpiozero_pin_factories group, so
> GPIOZERO_PIN_FACTORY=qnx already selects it. This change puts it at the
> head of the default list when sys.platform is QNX, so that a script written
> for Raspberry Pi OS (from gpiozero import LED; LED(17).on()) runs unchanged.
> When the package is not installed, or the machine is not a Raspberry Pi, the
> usual fallback warnings and error follow; the mock factory is selected with
> GPIOZERO_PIN_FACTORY=mock as everywhere else.

Touches: `gpiozero/devices.py` · Upstream status: QNX-specific

**[`0002-qnx-cpu-temperature-from-sensorsd.patch`](patches/0002-qnx-cpu-temperature-from-sensorsd.patch)** — QNX: CPUTemperature reads the sensorsd resource manager

> CPUTemperature's default sensor file is Linux's sysfs thermal zone, which
> QNX does not have, so CPUTemperature() raised FileNotFoundError there. On
> QNX the temperature sensors are the files of the sensorsd resource manager
> (the qnx-sensors package): /dev/sensors/soc on a Raspberry Pi 5,
> /dev/sensors/cpu-package on an Intel PC. They hold degrees Celsius with two
> decimals ("44.65"), not milli-degrees, so a file under /dev/sensors is not
> divided by 1000. Other platforms, and a sensor_file given by the caller that
> is not under /dev/sensors, behave as before.

Touches: `gpiozero/internal_devices.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-gpiozero; B=build/$QNX_ARCH/python3-gpiozero; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gpiozero: the GPIO library of Raspberry Pi OS for Python -- LED, PWMLED, RGBLED, Button, Buzzer, Motor, Servo, DistanceSensor, MCP3xxx converters over SPI, the board classes (LEDBoard, TrafficLights, Robot ...), the source/values tools, the internal devices (CPUTemperature, PingServer, TimeOfDay ...) and the pinout and pintest commands. Pure Python, built from the source distribution because it needs QNX patches. gpiozero reaches the pins through a "pin factory". Its own factories are for Linux (lgpio, RPi.GPIO, pigpio, sysfs/gpiomem); on QNX the factory is the python3-gpiozero-qnx component (patches/0001 makes it the default there), which drives a Raspberry Pi 5's header pins. The mock factory (GPIOZERO_PIN_FACTORY=mock) needs no hardware and works on every target. SPI devices use gpiozero's software SPI on the pins (there is no spidev). Not usable on QNX: LoadAverage (reads Linux's /proc/loadavg; give it a load_average_file), and the lgpio, rpigpio, pigpio and native factories.
- Python modules are imported, not linked: what they need is named here. The pin factory for real pins (python3-gpiozero-qnx) and the temperature files CPUTemperature reads (qnx-sensors' sensorsd) are used when they are installed; neither is required to import gpiozero or to use the mock pins.
- pinout (the board and its header as a diagram) and pintest are console scripts of the wheel.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-gpiozero`.

### 5. What it installs

38 files under `/usr/local`, 2 programs.

```
/usr/local/bin/pinout
/usr/local/bin/pintest
```

The complete list is `stage/<arch>/.manifest/python3-gpiozero` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-gpiozero
ls dists/8.0/*/ | grep '^python3-gpiozero-'
```

This writes `python3-gpiozero-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-gpiozero
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-gpiozero-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-gpiozero-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_gpiozero`](../../tests/src/) links python3-gpiozero the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-gpiozero`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-gpiozero
/usr/local/bin/qnx-port-tests/test_python3_gpiozero
```

```
== python3-gpiozero ==
  ok   ...
PASS python3-gpiozero
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_gpiozero` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_gpiozero`](../../tests/src/) -- a program linked against python3-gpiozero the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the installed distribution is gpiozero 2.0.1.post3
   - rpigpio
   - pintest
   - GPIOZERO_PIN_FACTORY=mock: LED(17) is on a MockFactory
   - the first default pin factory on QNX is gpiozero_qnx's: …
   - LED(17): output, off
   - on / off / toggle: pin 1, 0, 1
   - blink(n=2): the pin goes 1, 0, 1, 0
   - active_high=False: off is a high pin
   - active_high=False: on is a low pin
   - initial_value=True
   - a second LED on GPIO17: GPIOPinInUse
   - a closed LED raises GPIODeviceClosed
   - \"with LED(17)\" closes it
   - LED(99): PinInvalidPin
   - BOARD11 and J8:11 name GPIO17
   - PWMLED(18): 100 Hz, duty 0
   - value 0.25 is the pin's duty cycle
   - on() is duty 1, off() duty 0
   - value
   - blink with fades: … duty steps within 0..1, up to 1 and back to 0
   - RGBLED.color = Color(\"yellow\"): (1, 1, 0)
   - RGBLED duty cycles 0.2 / 0.4 / 0.6
   - PWMOutputDevice(frequency=440, initial_value=0.5)
   - TonalBuzzer plays A4 at 440 Hz
   - ... and 53 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpiozero 2.0.1_p3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-gpiozero-2.0.1_p3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpiozero 2.0.1_p3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-gpiozero-2.0.1_p3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.1.post3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-gpiozero=<version>`), sources in `ported/python3-gpiozero/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-gpiozero`; port one with `scripts/port-update python3-gpiozero`.

<details><summary>recipe.sh</summary>

```bash
# gpiozero: the GPIO library of Raspberry Pi OS for Python -- LED, PWMLED,
# RGBLED, Button, Buzzer, Motor, Servo, DistanceSensor, MCP3xxx converters
# over SPI, the board classes (LEDBoard, TrafficLights, Robot ...), the
# source/values tools, the internal devices (CPUTemperature, PingServer,
# TimeOfDay ...) and the pinout and pintest commands. Pure Python, built
# from the source distribution because it needs QNX patches.
#
# gpiozero reaches the pins through a "pin factory". Its own factories are
# for Linux (lgpio, RPi.GPIO, pigpio, sysfs/gpiomem); on QNX the factory is
# the python3-gpiozero-qnx component (patches/0001 makes it the default
# there), which drives a Raspberry Pi 5's header pins. The mock factory
# (GPIOZERO_PIN_FACTORY=mock) needs no hardware and works on every target.
# SPI devices use gpiozero's software SPI on the pins (there is no spidev).
#
# Not usable on QNX: LoadAverage (reads Linux's /proc/loadavg; give it a
# load_average_file), and the lgpio, rpigpio, pigpio and native factories.
VERSION=2.0.1.post3
TARBALL=https://files.pythonhosted.org/packages/67/63/864a3c36842cf7b05808aadf906763a024a1b13f2a4c8144e3163de91255/gpiozero-2.0.1.post3.tar.gz
SHA256=745feab6df463ac2e9de10c67e2dd9f396e668ba4e281e92381d6c460100a8f7
DEPS="python3 python3-colorzero"
# Python modules are imported, not linked: what they need is named here.
# The pin factory for real pins (python3-gpiozero-qnx) and the temperature
# files CPUTemperature reads (qnx-sensors' sensorsd) are used when they are
# installed; neither is required to import gpiozero or to use the mock pins.
RUNTIME_DEPS="python3 python3-colorzero"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
# pinout (the board and its header as a diagram) and pintest are console
# scripts of the wheel.
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
