# python3-spidev-qnx 1.0

> The spidev Python module (SpiDev class) for QNX: SPI devices through io-spi's devctl commands

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_spidev_qnx`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-spidev-qnx`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-spidev-qnx`](https://openqnx.github.io/oss/package/x86_64/python3-spidev-qnx.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-spidev-qnx.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-spidev-qnx` (dependencies come along); one version: `apk add python3-spidev-qnx=<version>` | `apk del python3-spidev-qnx` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-spidev-qnx` (dependencies first) | `oss-get remove python3-spidev-qnx` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-spidev-qnx && /usr/local/bin/qnx-port-tests/test_python3_spidev_qnx    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-spidev-qnx qnx-test-python3-spidev-qnx
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-spidev-qnx.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-spidev-qnx.list
rm var/lib/manual/python3-spidev-qnx.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-spidev-qnx` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3
```

<details><summary>Full build chain (15)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/python3-spidev-qnx/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-spidev-qnx; B=build/$QNX_ARCH/python3-spidev-qnx; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- spidev-qnx: the "spidev" Python module for QNX -- SPI devices from Python with the SpiDev class that libraries for displays, ADCs and radio modules (and gpiozero's hardware SPI) are written against: import spidev spi = spidev.SpiDev(); spi.open(0, 0) spi.max_speed_hz = 1000000; reply = spi.xfer2([0x01, 0x80, 0x00]) Written for this tree (files/, pure Python). The spidev module of PyPI is a C extension around the ioctls of the Linux spidev driver (/dev/spidevB.D, SPI_IOC_MESSAGE), which QNX does not have: its SPI controllers are served by io-spi, one device node per chip select under /dev/io-spi/, with the devctl() commands of the public header <hw/io-spi.h>. This module is the same class on top of those commands, through ctypes: xfer, xfer2, xfer3, readbytes, writebytes    DCMD_SPI_DATA_XCHNG mode, bits_per_word, max_speed_hz,           DCMD_SPI_SET_CONFIG; the lsbfirst, cshigh                             values at open() come from DCMD_SPI_GET_DEVINFO threewire, loop and no_cs have no io-spi counterpart (reading gives False, setting True raises an error). The names of the device nodes come from the io-spi configuration of the board; open(bus, device) tries the usual layouts and SPIDEV_QNX_PATH names another one. The API follows spidev 3.8.
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-spidev-qnx`.

### 5. What it installs

6 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-spidev-qnx` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-spidev-qnx
ls dists/8.0/*/ | grep '^python3-spidev-qnx-'
```

This writes `python3-spidev-qnx-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-spidev-qnx
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-spidev-qnx-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-spidev-qnx-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_spidev_qnx`](../../tests/src/) links python3-spidev-qnx the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-spidev-qnx`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-spidev-qnx
/usr/local/bin/qnx-port-tests/test_python3_spidev_qnx
```

```
== python3-spidev-qnx ==
  ok   ...
PASS python3-spidev-qnx
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_spidev_qnx` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_spidev_qnx`](../../tests/src/) -- a program linked against python3-spidev-qnx the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SpiDev
   - a new SpiDev is not connected
   - open(0, 1): mode 1, 8 bits, 500000 Hz, MSB first, CS active low read from the device
   - open() does not change the configuration
   - spi7-dev3
   - without a node for bus 97: FileNotFoundError that lists the names tried
   - mode = 3: DCMD_SPI_SET_CONFIG with CPHA and CPOL, 8 bits, MSB first, the unmanaged bit kept
   - mode = 0: CPHA and CPOL cleared
   - max_speed_hz = 1000000: the clock of the configuration
   - bits_per_word = 16: the word width field
   - lsbfirst = True: the MSB-first bit cleared
   - cshigh = True: chip select active high
   - mode = … is refused
   - bits_per_word = 7 is refused
   - a configuration the driver rejects: OSError, the property keeps its value
   - … reads False, setting it raises OSError(ENOTSUP)
   - read0 is kept, nothing is sent for it
   - xfer2: the 8 channels of the ADC model read 23, 123, ... 723
   - each is one DCMD_SPI_DATA_XCHNG of 3 bytes
   - xfer returns the bytes received as a list (ff f0 55 from the model)
   - bytes and tuples are accepted
   - values outside 0..255: the low 8 bits are sent, as by the Linux module
   - a speed for one transfer: configured, used, and the device's speed put back
   - the current speed given again: no reconfiguration
   - readbytes(4): four zero bytes are sent, the four received are returned
   - ... and 10 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-spidev-qnx 1.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-spidev-qnx-1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-spidev-qnx 1.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-spidev-qnx-1.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-spidev-qnx=<version>`), sources in `ported/python3-spidev-qnx/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-spidev-qnx`; port one with `scripts/port-update python3-spidev-qnx`.

<details><summary>recipe.sh</summary>

```bash
# spidev-qnx: the "spidev" Python module for QNX -- SPI devices from Python
# with the SpiDev class that libraries for displays, ADCs and radio modules
# (and gpiozero's hardware SPI) are written against:
#
#   import spidev
#   spi = spidev.SpiDev(); spi.open(0, 0)
#   spi.max_speed_hz = 1000000; reply = spi.xfer2([0x01, 0x80, 0x00])
#
# Written for this tree (files/, pure Python). The spidev module of PyPI is
# a C extension around the ioctls of the Linux spidev driver
# (/dev/spidevB.D, SPI_IOC_MESSAGE), which QNX does not have: its SPI
# controllers are served by io-spi, one device node per chip select under
# /dev/io-spi/, with the devctl() commands of the public header
# <hw/io-spi.h>. This module is the same class on top of those commands,
# through ctypes:
#
#   xfer, xfer2, xfer3, readbytes, writebytes    DCMD_SPI_DATA_XCHNG
#   mode, bits_per_word, max_speed_hz,           DCMD_SPI_SET_CONFIG; the
#   lsbfirst, cshigh                             values at open() come from
#                                                DCMD_SPI_GET_DEVINFO
#
# threewire, loop and no_cs have no io-spi counterpart (reading gives
# False, setting True raises an error). The names of the device nodes come
# from the io-spi configuration of the board; open(bus, device) tries the
# usual layouts and SPIDEV_QNX_PATH names another one. The API follows
# spidev 3.8.
VERSION=1.0
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/python3-spidev-qnx/files/." "$SRCROOT/"; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
