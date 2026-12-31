# avrdude: programs AVR microcontrollers: flash, EEPROM, fuses and lock bits,
# through a boot loader on a serial port (Arduino) or a USB programmer, with a
# terminal mode ("avrdude -c arduino -p m328p -P /dev/serusb1 -U flash:w:a.hex").
VERSION=8.3
TARBALL=https://github.com/avrdudes/avrdude/archive/refs/tags/v8.3.tar.gz
SHA256=6c6fe3606f2ef331e502fb9c1d418ba09eb9705e811efbe18259025a9787ee3d
# USB programmers are reached through libusb (USBasp, CH341A), its old 0.1
# interface (USBtiny, AVRISP mkII, JTAGICE mkII, PICkit, FLIP boot loaders),
# hidapi (Atmel-ICE, mEDBG) and libftdi (FTDI chips); serial ports through
# libserialport. ELF files are read with elfutils' libelf; the terminal mode
# ("avrdude -t") edits its command line with readline.
DEPS="libusb libusb-compat hidapi libftdi libserialport elfutils readline ncurses"
RUNTIME_DEPS="elfutils"   # its library is in a private directory, which no package dependency finds by itself
BUILDSYS=cmake
# elfutils keeps to a directory of its own. The SDP has a static libelf, which
# cannot go into a shared library on x86_64.
ELFUTILS=$PREFIX/opt/elfutils
CMAKE_ARGS_EXTRA=( "-DCMAKE_C_FLAGS=-I$STAGE$ELFUTILS/include -isystem $STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
  -DHAVE_LIBELF="$STAGE$ELFUTILS/lib/libelf.so" -DCMAKE_INSTALL_RPATH="$ELFUTILS/lib"
  -DBUILD_SHARED_LIBS=ON -DBUILD_DOC=OFF
  -DHAVE_LINUXGPIO=OFF -DHAVE_LINUXSPI=OFF -DHAVE_PARPORT=OFF
  -DCMAKE_INSTALL_SYSCONFDIR=etc -DFORCE_DISABLE_PYTHON_SUPPORT=ON
  -DCMAKE_DISABLE_FIND_PACKAGE_Git=ON )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  # elf2tag, a shell script for making avrdude terminal scripts from ELF files,
  # needs avr-gcc's tools.
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/avrdude/COPYING"
}
