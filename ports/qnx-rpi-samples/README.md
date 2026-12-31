# qnx-rpi-samples 0-git-20261210

> QNX's Raspberry Pi hardware component samples for I2C and SPI parts (LCD 1602, BH1750, SHT3x, BNO055, ICM-20948, PCF8591, PCA9685, MAX7219, MCP3008, WS281x strips) and their C libraries librpi_i2c, librpi_spi, librpi_ws281x, libpca9685

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_qnx_rpi_samples`](../../tests/src/) |

## Install and remove on a target

Not published as a package yet: build it as below, then `scripts/qnxpkg` makes `qnx-rpi-samples` and `qnx-rpi-samples-dev`, which install and remove like every other package ([INSTALL.md](../../INSTALL.md), [docs/packages.md](../../docs/packages.md)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild qnx-rpi-samples` performs exactly the same steps (2–5) in one command.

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

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() {
  git init -q "$SRCROOT" && git -C "$SRCROOT" remote add origin "$SAMPLES_GIT" \
    && git -C "$SRCROOT" fetch -q --depth 1 origin "$COMMIT" \
    && git -C "$SRCROOT" -c advice.detachedHead=false checkout -q FETCH_HEAD || return 1
  # the files that are not redistributable, and the history that has them
  rm -rf "$SRCROOT/.git" "$SRCROOT/common/system" "$SRCROOT/common/rpi_gpio"
  # a later commit may add such a file somewhere else: stop then
  if grep -rlE 'QNXLicenseC|obtain a written license' "$SRCROOT"; then
    echo "!! files under a QNX licence left in the source tree"; rm -rf "$SRCROOT"; return 1
  fi
}
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/qnx-rpi-samples < ports/qnx-rpi-samples/patches/0001-rpi-i2c-spi-descriptor-table-lock-and-bounds.patch
patch -p1 -d src/qnx-rpi-samples < ports/qnx-rpi-samples/patches/0002-rpi-ws281x-clear-the-transfer-buffer.patch
patch -p1 -d src/qnx-rpi-samples < ports/qnx-rpi-samples/patches/0003-rpi-ws281x-return-code-texts-and-failed-init.patch
```

**[`0001-rpi-i2c-spi-descriptor-table-lock-and-bounds.patch`](patches/0001-rpi-i2c-spi-descriptor-table-lock-and-bounds.patch)** — rpi_i2c, rpi_spi: release the descriptor lock on every path, check the index

> Both libraries keep the open device descriptors in a table that a mutex
> protects. When the device cannot be opened (no such bus, no driver, no
> permission) the function returned with the mutex still locked, so the next
> call from another thread waited for ever; the same when close() failed. The
> mutex itself was never initialised. The bus (and SPI device) number indexed
> the table unchecked: bus 10 or higher read and wrote behind it, and a large
> number overflowed the 15 byte device name of the I2C library.
>
> Initialise the mutex statically, unlock it before every return, and answer
> a number outside the table like a bus that is not there (ENODEV, the
> "not connected" result). errno of the failed open() is kept for the
> caller's perror(). rpi_spi.c used the pthread functions without their
> header.

Touches: `common/rpi_i2c/rpi_i2c.c`, `common/rpi_spi/rpi_spi.c` · Upstream status: Pending

**[`0002-rpi-ws281x-clear-the-transfer-buffer.patch`](patches/0002-rpi-ws281x-clear-the-transfer-buffer.patch)** — rpi_ws281x: clear the whole SPI transfer buffer

> The buffer sent to the strip is 44 idle bytes, the bytes of the LEDs and 8
> more bytes. It comes from malloc(), and only its first words were set to 0
> (one word per LED, a count left from the PWM version of the library);
> render writes the LED bytes only. The rest, most of the idle bytes before
> and the bytes after the LEDs, went out with whatever the memory held, which
> the strip can take for the start of a frame or for more LEDs.
>
> Clear the whole buffer when it is allocated.

Touches: `common/rpi_ws281x/rpi_ws281x.c` · Upstream status: Pending

**[`0003-rpi-ws281x-return-code-texts-and-failed-init.patch`](patches/0003-rpi-ws281x-return-code-texts-and-failed-init.patch)** — rpi_ws281x: texts of the return codes, and the state after a failed init

> ws2811_get_return_t_str() used the negated code as the index of the table of
> texts. The codes are not consecutive here (the QNX version of the library
> dropped most of the original ones): with 7 texts and the codes 0, -1, -2,
> -11 .. -14, "Selected GPIO not possible", "Unable to initialize SPI" and
> "SPI transfer error" were never found and the answer was the empty string, so
> a program printed "ws2811_init failed: " and no reason. Look the code up.
>
> When the SPI device could not be opened or configured, ws2811_init() returned
> its error with the LED buffers already allocated and without a transfer
> buffer: the structure looked initialised, and ws2811_render() then wrote
> through a null pointer (SIGSEGV). Undo everything on that path, as the
> out-of-memory path already does, and free the device data on the paths that
> refuse a GPIO. ws2811_render(), ws2811_wait() and ws2811_fini() of a structure
> that is not initialised return (WS2811_ERROR_GENERIC) instead of crashing.
> ws2811_cleanup() also frees the transfer buffer, which was leaked.

Touches: `common/rpi_ws281x/rpi_ws281x.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/qnx-rpi-samples; B=build/$QNX_ARCH/qnx-rpi-samples; mkdir -p $B
```

```bash
do_build() {
  local cc="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" ar="$QNX_HOST/usr/bin/$QNX_TRIPLE-ar"
  local cflags="-O2 -Wall -fmessage-length=0 -fPIC $QNX_PREFIX_MAP_FLAGS" inc="" d name src dirs libs l ll
  rm -rf "$B" && mkdir -p "$B/lib" "$B/bin" "$B/obj" || return 1
  for d in $SAMPLES_INC; do inc="$inc -I$S/$d"; done
  # nothing that is compiled may ask for the GPIO header
  if grep -lE 'rpi_gpio\.h' $(printf '%s\n%s\n' "$SAMPLES_LIBS" "$SAMPLES_PROGS" | cut -s -d'|' -f2 | sed "s|^|$S/|"); then
    echo "!! a source of this component includes the GPIO header"; return 1
  fi
  echo "$SAMPLES_LIBS" | while IFS='|' read -r name src dirs; do
    [ -n "$name" ] || continue
    ll=""; for d in $dirs; do ll="$ll -I$S/$d"; done
    $cc $cflags $ll -c "$S/$src" -o "$B/obj/$name.o" && $ar rc "$B/lib/lib$name.a" "$B/obj/$name.o" || exit 1
  done || return 1
  echo "$SAMPLES_PROGS" | while IFS='|' read -r name src libs; do
    [ -n "$name" ] || continue
    ll=""; for l in $libs; do ll="$ll -l$l"; done
    $cc $cflags $inc "$S/$src" -o "$B/bin/$name" -L"$B/lib" $ll -lm || exit 1
  done
}
```

```bash
do_install() {
  local doc="$STAGE$PREFIX/share/qnx-rpi-samples" d name src rest dir
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include/motor_kit" "$STAGE$PREFIX/libexec/qnx-rpi-samples" "$doc" || return 1
  install -m 644 "$B"/lib/*.a "$STAGE$PREFIX/lib/" || return 1
  install -m 755 "$B"/bin/* "$STAGE$PREFIX/libexec/qnx-rpi-samples/" || return 1
  install -m 644 "$S/common/rpi_i2c/public/rpi_i2c.h" "$S/common/rpi_spi/public/rpi_spi.h" \
    "$S/common/rpi_ws281x/public/rpi_ws281x.h" "$S/pca9685-servo-controller/c/public/pca9685.h" \
    "$STAGE$PREFIX/include/" || return 1
  install -m 644 "$S"/adafruit-dc-stepper-hat/c/public/motor_kit/*.h "$STAGE$PREFIX/include/motor_kit/" || return 1
  # The licence, and for every library and sample its README (wiring, how to
  # run it; the pictures they show stay upstream); for the samples also the
  # source, which is what they are for. The library sources are not copied:
  # they are the patched ones.
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/qnx-rpi-samples/LICENSE" || return 1
  install -m 644 "$S/README.md" "$doc/" || return 1
  printf '%s\n%s\n' "$SAMPLES_LIBS" "$SAMPLES_PROGS" | while IFS='|' read -r name src rest; do
    [ -n "$src" ] || continue
    install -d "$doc/$name" || exit 1
    case "$SAMPLES_LIBS" in *"|$src|"*) ;; *) install -m 644 "$S/$src" "$doc/$name/" || exit 1 ;; esac
    # the README is in the sample's top directory
    dir=$(dirname "$src")
    while [ "$dir" != . ] && [ ! -f "$S/$dir/README.md" ]; do dir=$(dirname "$dir"); done
    if [ "$dir" != . ]; then install -m 644 "$S/$dir/README.md" "$doc/$name/" || exit 1; fi
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qnx-rpi-samples: QNX's sample programs for hardware components on the 40-pin header of a Raspberry Pi 4 / 5 (sensors, displays, motor and LED drivers on I2C and SPI), and the small C libraries they are written on: librpi_i2c      smbus_read_byte_data(), smbus_write_block_data(), ... on the I2C driver (/dev/i2cN, devctl() of <hw/i2c.h>) librpi_spi      rpi_spi_configure_device(), rpi_spi_write_read_data() on the SPI driver (/dev/io-spi/spiN/devM, <hw/io-spi.h>) librpi_ws281x   WS281x / SK6812 LED strips driven from the SPI MOSI pin libpca9685      the PCA9685 16-channel PWM controller (servos) libadafruit-motorkit   DC and stepper motors on the Adafruit motor HAT and 16 programs, installed in libexec/qnx-rpi-samples with their source and README in share/qnx-rpi-samples (not share/doc, which goes into the -dev package: the source is what a sample is for): lcd-1602, light-sensor-bh-1750, temp-humidity-sht3x, imu-bno055, imu-icm-20948, sn3218a-rgb-led, the three pcf8591 programs, pca9685-servo-controller, adafruit-dc-motor-test, adafruit-stepper-test (I2C), led-max7219-matrix-8x8, mcp-3008-joystick, joystick-matrix-game (SPI) and rpi-ws281x-rainbow (LED strip). The I2C programs use bus 1 and must be able to open /dev/i2c1 (root). Not part of this component: everything that talks to the GPIO resource manager of QNX's own Raspberry Pi images (/dev/gpio/msg). Its interface header, common/system/gpio/sys/rpi_gpio.h, is not covered by the Apache licence of the repository, so the header, the client library written on it (common/rpi_gpio) and the 12 samples that include it (led-blink, led-button, servo, keypad-numeric, ...) are left out, and the header is removed from the source tree right after the download (do_fetch): no archive of the source made from that tree contains it. The Python variants of the samples are not installed either; most need the rpi_gpio module of those images. mini_fastled and its three demos are left out as well: the files are adapted from the FastLED library but do not carry its copyright notice. Upstream has no release and no tag: the source is pinned to a commit and the version is its date.
- Not named GIT: the generic fetch would keep the whole tree, and with it the header that must not be redistributed.
- The samples are for the Raspberry Pi boards.
- Upstream has one hand-written make file per library and per sample, with no install rule; they name the debug build directories of each other, several link the GPIO library without using it, and they compile without optimisation. The same sources are compiled here directly, with the options of upstream's release profile. name | sources | include directories | libraries
- The public headers, as the samples include them.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH qnx-rpi-samples`.

### 5. What it installs

67 files under `/usr/local`, 7 headers.

The complete list is `stage/<arch>/.manifest/qnx-rpi-samples` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa qnx-rpi-samples
ls dists/8.0/*/ | grep '^qnx-rpi-samples-'
```

This writes `qnx-rpi-samples-<ver>-r0.tar.gz` (run time) and `qnx-rpi-samples-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add qnx-rpi-samples
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/qnx-rpi-samples-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/qnx-rpi-samples-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_qnx_rpi_samples`](../../tests/src/) links qnx-rpi-samples the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-qnx-rpi-samples`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-qnx-rpi-samples
/usr/local/bin/qnx-port-tests/test_qnx_rpi_samples
```

```
== qnx-rpi-samples ==
  ok   ...
PASS qnx-rpi-samples
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_qnx_rpi_samples` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_qnx_rpi_samples`](../../tests/src/) -- a program linked against qnx-rpi-samples the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the 16 sample programs are installed
   - the archives, headers, licence, sample sources and their documentation are installed
   - the GPIO resource manager's header is not installed
   - pca9685-servo-controller -h: the options, rc 0
   - pca9685-servo-controller without arguments: refused, rc 1
   - pca9685-servo-controller: an off value above 4096 is refused
   - librpi_i2c: a bus that is not there is I2C_ERROR_NOT_CONNECTED, also on the second call
   - librpi_i2c: a bus number outside the table (10, 4000000000) is I2C_ERROR_NOT_CONNECTED
   - librpi_i2c: smbus_cleanup() of a bus that was never open
   - librpi_spi: a device that is not there is SPI_ERROR_NOT_CONNECTED, also on the second call
   - librpi_spi: numbers outside the table (bus 6, device 10) are SPI_ERROR_NOT_CONNECTED
   - a second thread gets the same answers (the locks were released)
   - librpi_ws281x: the texts of the return codes
   - librpi_ws281x: GPIO 5 is not an SPI data pin: refused
   - librpi_ws281x: ws2811_render() after the refused init is an error, not a crash
   - librpi_ws281x: no SPI device: WS2811_ERROR_SPI_SETUP, and nothing stays allocated
   - librpi_ws281x: ws2811_render() after the failed init is an error, not a crash
   - libpca9685: the controller at 0x40 is initialised
   - libpca9685: MODE1 is ALLCALL without SLEEP, MODE2 totem pole
   - libpca9685: channel 16 is refused
   - pca9685-servo-controller -b <bus> -a 64 5 0 1024: LED5 (0x1A) gets on 0, off 1024
   - rpi_spi_configure_device: mode and clock rate reach the driver
   - rpi_spi_write_read_data: four bytes sent, the device's answer returned
   - rpi_spi_write_read_data without a read buffer: sent
   - rpi_spi_write_read_data: no data and no write buffer are SPI_ERROR_BAD_ARGUMENT, nothing sent
   - ... and 15 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-rpi-samples 0_git20261210-r0 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/qnx-rpi-samples-0_git20261210-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-rpi-samples 0_git20261210-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/qnx-rpi-samples-0_git20261210-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0-git-20261210**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add qnx-rpi-samples=<version>`), sources in `ported/qnx-rpi-samples/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates qnx-rpi-samples`; port one with `scripts/port-update qnx-rpi-samples`.

<details><summary>recipe.sh</summary>

```bash
# qnx-rpi-samples: QNX's sample programs for hardware components on the
# 40-pin header of a Raspberry Pi 4 / 5 (sensors, displays, motor and LED
# drivers on I2C and SPI), and the small C libraries they are written on:
#
#   librpi_i2c      smbus_read_byte_data(), smbus_write_block_data(), ...
#                   on the I2C driver (/dev/i2cN, devctl() of <hw/i2c.h>)
#   librpi_spi      rpi_spi_configure_device(), rpi_spi_write_read_data()
#                   on the SPI driver (/dev/io-spi/spiN/devM, <hw/io-spi.h>)
#   librpi_ws281x   WS281x / SK6812 LED strips driven from the SPI MOSI pin
#   libpca9685      the PCA9685 16-channel PWM controller (servos)
#   libadafruit-motorkit   DC and stepper motors on the Adafruit motor HAT
#
# and 16 programs, installed in libexec/qnx-rpi-samples with their source
# and README in share/qnx-rpi-samples (not share/doc, which goes into the -dev
# package: the source is what a sample is for): lcd-1602, light-sensor-bh-1750,
# temp-humidity-sht3x, imu-bno055, imu-icm-20948, sn3218a-rgb-led, the three
# pcf8591 programs, pca9685-servo-controller, adafruit-dc-motor-test,
# adafruit-stepper-test (I2C), led-max7219-matrix-8x8, mcp-3008-joystick,
# joystick-matrix-game (SPI) and rpi-ws281x-rainbow (LED strip). The I2C
# programs use bus 1 and must be able to open /dev/i2c1 (root).
#
# Not part of this component: everything that talks to the GPIO resource
# manager of QNX's own Raspberry Pi images (/dev/gpio/msg). Its interface
# header, common/system/gpio/sys/rpi_gpio.h, is not covered by the Apache
# licence of the repository, so the header, the client library written on it
# (common/rpi_gpio) and the 12 samples that include it (led-blink,
# led-button, servo, keypad-numeric, ...) are left out, and the header is
# removed from the source tree right after the download (do_fetch): no
# archive of the source made from that tree contains it. The Python variants
# of the samples are not installed either; most need the rpi_gpio module of
# those images. mini_fastled and its three demos are left out as well: the
# files are adapted from the FastLED library but do not carry its copyright
# notice.
#
# Upstream has no release and no tag: the source is pinned to a commit and
# the version is its date.
VERSION=0-git-20261210; COMMIT=4d3db29046f3a732508f976bcb94970326838aba
# Not named GIT: the generic fetch would keep the whole tree, and with it
# the header that must not be redistributed.
SAMPLES_GIT=https://github.com/qnx/Raspberry-Pi-Hardware-Component-Samples.git
# The samples are for the Raspberry Pi boards.
ARCHES_SUPPORTED="aarch64le"
BUILDSYS=custom
do_fetch() {
  git init -q "$SRCROOT" && git -C "$SRCROOT" remote add origin "$SAMPLES_GIT" \
    && git -C "$SRCROOT" fetch -q --depth 1 origin "$COMMIT" \
    && git -C "$SRCROOT" -c advice.detachedHead=false checkout -q FETCH_HEAD || return 1
  # the files that are not redistributable, and the history that has them
  rm -rf "$SRCROOT/.git" "$SRCROOT/common/system" "$SRCROOT/common/rpi_gpio"
  # a later commit may add such a file somewhere else: stop then
  if grep -rlE 'QNXLicenseC|obtain a written license' "$SRCROOT"; then
    echo "!! files under a QNX licence left in the source tree"; rm -rf "$SRCROOT"; return 1
  fi
}

# Upstream has one hand-written make file per library and per sample, with
# no install rule; they name the debug build directories of each other,
# several link the GPIO library without using it, and they compile without
# optimisation. The same sources are compiled here directly, with the
# options of upstream's release profile.
# name | sources | include directories | libraries
SAMPLES_LIBS="
rpi_i2c|common/rpi_i2c/rpi_i2c.c|common/rpi_i2c
rpi_spi|common/rpi_spi/rpi_spi.c|common/rpi_spi
rpi_ws281x|common/rpi_ws281x/rpi_ws281x.c|common/rpi_ws281x common/rpi_spi/public
pca9685|pca9685-servo-controller/c/lib/pca9685.c|pca9685-servo-controller/c/public common/rpi_i2c/public
adafruit-motorkit|adafruit-dc-stepper-hat/c/lib/motor_kit.c|adafruit-dc-stepper-hat/c/public pca9685-servo-controller/c/public common/rpi_i2c/public
"
SAMPLES_PROGS="
lcd-1602|lcd-1602/c/src/lcd-1602.c|rpi_i2c
light-sensor-bh-1750|light-sensor-bh-1750/c/src/light-sensor-bh-1750.c|rpi_i2c
temp-humidity-sht3x|temp-humidity-sht3x/c/src/temp-humidity-sht3x.c|rpi_i2c
imu-bno055|adafruit-imu-bno055/c/src/imu-bno055.c|rpi_i2c
imu-icm-20948|imu-icm20948/c/src/imu-icm-20948.c|rpi_i2c
sn3218a-rgb-led|sn3218a-rgb-led/c/src/sn3218a-rgb-led.c|rpi_i2c
pcf8591-10kpot|pcf8591/pcf8591-10kpot/c/pcf8591-10kpot.c|rpi_i2c
pcf8591-10kpot-led-control|pcf8591/pcf8591-10kpot-led-control/c/pcf8591-10kpot-led-control.c|rpi_i2c
pcf8591-ggboard|pcf8591/pcf8591-ggboard/c/pcf8591-ggboard.c|rpi_i2c
pca9685-servo-controller|pca9685-servo-controller/c/bin/pca9685-servo-controller.c|pca9685 rpi_i2c
adafruit-dc-motor-test|adafruit-dc-stepper-hat/c/motor/adafruit-dc-hat.c|adafruit-motorkit pca9685 rpi_i2c
adafruit-stepper-test|adafruit-dc-stepper-hat/c/stepper/adafruit-stepper-hat.c|adafruit-motorkit pca9685 rpi_i2c
led-max7219-matrix-8x8|led-max7219-matrix-8x8/c/src/led-max7219-matrix-8x8.c|rpi_spi
mcp-3008-joystick|mcp-3008-joystick/c/src/mcp-3008-joystick.c|rpi_spi
joystick-matrix-game|joystick-matrix-game/c/src/joystick-matrix-game.c|rpi_spi
rpi-ws281x-rainbow|led-strip-matrix/rpi-ws281x-rainbow/rpi_ws281x_rainbow.c|rpi_ws281x rpi_spi
"
# The public headers, as the samples include them.
SAMPLES_INC="common/rpi_i2c/public common/rpi_spi/public common/rpi_ws281x/public
  pca9685-servo-controller/c/public adafruit-dc-stepper-hat/c/public"
do_build() {
  local cc="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" ar="$QNX_HOST/usr/bin/$QNX_TRIPLE-ar"
  local cflags="-O2 -Wall -fmessage-length=0 -fPIC $QNX_PREFIX_MAP_FLAGS" inc="" d name src dirs libs l ll
  rm -rf "$B" && mkdir -p "$B/lib" "$B/bin" "$B/obj" || return 1
  for d in $SAMPLES_INC; do inc="$inc -I$S/$d"; done
  # nothing that is compiled may ask for the GPIO header
  if grep -lE 'rpi_gpio\.h' $(printf '%s\n%s\n' "$SAMPLES_LIBS" "$SAMPLES_PROGS" | cut -s -d'|' -f2 | sed "s|^|$S/|"); then
    echo "!! a source of this component includes the GPIO header"; return 1
  fi
  echo "$SAMPLES_LIBS" | while IFS='|' read -r name src dirs; do
    [ -n "$name" ] || continue
    ll=""; for d in $dirs; do ll="$ll -I$S/$d"; done
    $cc $cflags $ll -c "$S/$src" -o "$B/obj/$name.o" && $ar rc "$B/lib/lib$name.a" "$B/obj/$name.o" || exit 1
  done || return 1
  echo "$SAMPLES_PROGS" | while IFS='|' read -r name src libs; do
    [ -n "$name" ] || continue
    ll=""; for l in $libs; do ll="$ll -l$l"; done
    $cc $cflags $inc "$S/$src" -o "$B/bin/$name" -L"$B/lib" $ll -lm || exit 1
  done
}
do_install() {
  local doc="$STAGE$PREFIX/share/qnx-rpi-samples" d name src rest dir
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include/motor_kit" "$STAGE$PREFIX/libexec/qnx-rpi-samples" "$doc" || return 1
  install -m 644 "$B"/lib/*.a "$STAGE$PREFIX/lib/" || return 1
  install -m 755 "$B"/bin/* "$STAGE$PREFIX/libexec/qnx-rpi-samples/" || return 1
  install -m 644 "$S/common/rpi_i2c/public/rpi_i2c.h" "$S/common/rpi_spi/public/rpi_spi.h" \
    "$S/common/rpi_ws281x/public/rpi_ws281x.h" "$S/pca9685-servo-controller/c/public/pca9685.h" \
    "$STAGE$PREFIX/include/" || return 1
  install -m 644 "$S"/adafruit-dc-stepper-hat/c/public/motor_kit/*.h "$STAGE$PREFIX/include/motor_kit/" || return 1
  # The licence, and for every library and sample its README (wiring, how to
  # run it; the pictures they show stay upstream); for the samples also the
  # source, which is what they are for. The library sources are not copied:
  # they are the patched ones.
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/qnx-rpi-samples/LICENSE" || return 1
  install -m 644 "$S/README.md" "$doc/" || return 1
  printf '%s\n%s\n' "$SAMPLES_LIBS" "$SAMPLES_PROGS" | while IFS='|' read -r name src rest; do
    [ -n "$src" ] || continue
    install -d "$doc/$name" || exit 1
    case "$SAMPLES_LIBS" in *"|$src|"*) ;; *) install -m 644 "$S/$src" "$doc/$name/" || exit 1 ;; esac
    # the README is in the sample's top directory
    dir=$(dirname "$src")
    while [ "$dir" != . ] && [ ! -f "$S/$dir/README.md" ]; do dir=$(dirname "$dir"); done
    if [ "$dir" != . ]; then install -m 644 "$S/$dir/README.md" "$doc/$name/" || exit 1; fi
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
