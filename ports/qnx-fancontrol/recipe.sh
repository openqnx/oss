# qnx-fancontrol: the cooling fan follows the temperature, as on Raspberry Pi
# OS. Written for this tree (files/src/, C).
#
# The Raspberry Pi 5 BSP's fan driver (fan-rpi5) gives /dev/fan, a number
# 0..255 that is read and written as text, and the BSP's start script sets
# one fixed speed. This component adds what is missing:
#
#   fancontrold     a daemon: every interval it reads the temperature
#                   (qnx-sensors' sensorsd, /dev/sensors/soc) and writes the
#                   speed of the step that temperature belongs to. Steps are
#                   left with a hysteresis; when the temperature cannot be
#                   read the fan runs at the failsafe speed. Its state is
#                   /dev/fancontrol (read), commands are written there.
#   qnx-fancontrol  the command: status (-j JSON), set SPEED, auto, table,
#                   check FILE, try TEMP... . Without fancontrold it reads and
#                   writes /dev/fan directly.
#   share/qnx-fancontrol/qnx-fancontrol.conf
#                   the settings file with the built-in values (four steps:
#                   50 C -> 75, 60 C -> 125, 67.5 C -> 175, 75 C -> 250,
#                   5 C hysteresis); copy it to etc/ to change them.
#
# Only the driver's device file is used (plain open/read/write); nothing is
# built against the BSP. Where there is no fan device (any x86_64 machine, a
# VM) both programs say "no supported fan device" and exit 1.
#
# Start, after the BSP's fan driver and sensorsd:   sensorsd; fancontrold
# fancontrold needs root. It goes into the background only once its state
# file is attached and its timer is set, so its exit status tells whether it
# runs (0) or not (1, with the reason on stderr).
#
# Units: -i is milliseconds, the settings file's `interval` is seconds.
# At start a temperature that cannot be read means the failsafe speed at
# once; while it runs, only after three readings in a row have failed.
#
#   fancontrold [-f] [-v] [-T] [-c file] [-F device] [-t file] [-i ms] [-p path]
#   qnx-fancontrol [-j] [-c file] [-F device] [-t file] [-p path] [-T] [command]
VERSION=1.0
BUILDSYS=custom
RUNTIME_DEPS="qnx-sensors"
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-fancontrol/files/." "$SRCROOT/"; }
qfan_cc() { "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I"$S/src" "$@"; }
do_build() {
  mkdir -p "$B" || return 1
  qfan_cc -o "$B/fancontrold" "$S/src/fancontrold.c" "$S/src/fancommon.c" || return 1
  qfan_cc -o "$B/qnx-fancontrol" "$S/src/qnx-fancontrol.c" "$S/src/fancommon.c" || return 1
}
do_install() {
  install -Dm755 "$B/fancontrold" "$STAGE$PREFIX/sbin/fancontrold" || return 1
  install -Dm755 "$B/qnx-fancontrol" "$STAGE$PREFIX/bin/qnx-fancontrol" || return 1
  install -Dm644 "$S/qnx-fancontrol.conf" "$STAGE$PREFIX/share/qnx-fancontrol/qnx-fancontrol.conf" || return 1
}
