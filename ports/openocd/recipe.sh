# openocd: on-chip debugger. Drives JTAG and SWD adapters (CMSIS-DAP, ST-Link,
# J-Link, FTDI ...), programs flash, and serves GDB, telnet and Tcl clients:
#   openocd -f interface/cmsis-dap.cfg -f target/rp2040.cfg
VERSION=0.12.0
TARBALL=https://downloads.sourceforge.net/project/openocd/openocd/0.12.0/openocd-0.12.0.tar.gz
SHA256=bb367fd19ab96a65ee5b269b60326d9f36bca1c64d9865cc36985d3651aba563
# Adapters are found through libusb's QNX backend, HID ones through hidapi.
DEPS="libusb hidapi libftdi capstone"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-werror --disable-doxygen-html --disable-parport
  # Adapters without hardware: a dummy, the bitbang protocol of simulators.
  --enable-dummy --enable-remote-bitbang --enable-jtag_vpi --enable-jtag_dpi
  --disable-linuxgpiod )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # Rules for Linux' udev.
  rm -f "$STAGE$PREFIX/share/openocd/contrib/60-openocd.rules"
  install -Dm644 "$S/jimtcl/LICENSE" "$STAGE$PREFIX/share/licenses/openocd/LICENSE.jimtcl"
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/openocd/COPYING"
}
