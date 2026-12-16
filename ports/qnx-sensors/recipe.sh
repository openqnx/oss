# qnx-sensors: temperature sensors for QNX 8.0, read like Linux's lm-sensors.
# Written for this tree (files/src/, C). QNX has no hwmon/thermal framework
# and no lm-sensors; this component reads the temperature hardware itself:
#
#   sensorsd     a resource manager: /dev/sensors/<name> is one sensor in
#                degrees C (`cat /dev/sensors/cpu-package` -> "44.65"), and
#                /dev/sensors/all every sensor (tab separated: name,
#                milli-degrees, critical, chip, source, label). Read only.
#   qnx-sensors  the `sensors` command: a readable list per chip, -j JSON;
#                through sensorsd when it runs, else the hardware directly.
#
# Backends, each found at run time (what is not there is skipped):
#   x86_64   Intel 4th generation Core (Haswell) host bridge: the package
#            control unit's package / core / graphics temperatures and TjMax
#            in the MCHBAR window (QNX gives no way to read MSRs, so the
#            digital thermal sensor MSRs are out of reach; these registers
#            carry the same sensor). ITE IT86xx/IT87xx Super I/O hardware
#            monitor (temperatures 1-3; a PECI channel relative to TjMax is
#            shown as an absolute CPU temperature). NVIDIA Pascal GPUs
#            (GP10x), read only from BAR0.
#   aarch64  Raspberry Pi 5: the BCM2712 AVS monitor's temperature (the
#            sensor and formula Linux's bcm2711_thermal uses).
# Hardware access is read only; the only writes are what reading needs (the
# Super I/O configuration entry key, logical device select and exit, and the
# hardware monitor's index register). No fan or voltage settings are touched.
#
#   sensorsd [-f] [-v] [-x backend,...] [-i ms] [-d dir]
#   qnx-sensors [-j] [-d] [-v] [-x backend,...] [-p dir] [name ...]
VERSION=1.0
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-sensors/files/." "$SRCROOT/"; }
qsens_cc() { "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I"$S/src" "$@"; }
do_build() {
  local libs=(); [ "$QNX_ARCH" = x86_64 ] && libs=(-lpci)
  mkdir -p "$B" || return 1
  qsens_cc -o "$B/sensorsd" "$S/src/sensorsd.c" "$S/src/backends.c" "${libs[@]}" || return 1
  qsens_cc -o "$B/qnx-sensors" "$S/src/qnx-sensors.c" "$S/src/backends.c" "${libs[@]}" || return 1
}
do_install() {
  install -Dm755 "$B/sensorsd" "$STAGE$PREFIX/sbin/sensorsd" || return 1
  install -Dm755 "$B/qnx-sensors" "$STAGE$PREFIX/bin/qnx-sensors" || return 1
}
