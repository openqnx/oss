# python3-smbus: the "smbus" Python module of i2c-tools (py-smbus) -- the
# SMBus class (read_byte_data, write_word_data, read_i2c_block_data, ...)
# that scripts for sensors and displays import ("import smbus;
# bus = smbus.SMBus(1)"). A C extension on libi2c.
#
# On QNX SMBus(N) opens /dev/i2cN and the transfers go through the QNX layer
# of libi2c (i2c-tools) to the I2C driver: patch 0001. Not available there:
# write_quick, read_block_data, block_process_call and PEC (they raise
# IOError). The process needs access to the device file (root).
# python3-smbus2 is a different, pure-Python implementation of the same
# interface ("import smbus2").
VERSION=4.4
TARBALL=https://mirrors.edge.kernel.org/pub/software/utils/i2c-tools/i2c-tools-4.4.tar.xz
SHA256=8b15f0a880ab87280c40cfd7235cfff28134bf14d5646c07518b1ff6642a2473
# libi2c.so.0 and <i2c/smbus.h> come from i2c-tools.
DEPS="python3 i2c-tools"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  # Only py-smbus is built, from a copy in the build tree (the source tree is
  # shared by both architectures). Its setup.py names ../include and ../lib
  # of the i2c-tools source: they do not exist next to the copy, so the
  # header and the library of the staged i2c-tools are the ones used.
  rm -rf "$B/src" && mkdir -p "$B/src" && cp -a "$S/py-smbus/." "$B/src/" || return 1
  S="$B/src" CFLAGS="-O2 -Wall -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
