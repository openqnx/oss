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
