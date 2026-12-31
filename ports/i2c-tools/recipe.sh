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
