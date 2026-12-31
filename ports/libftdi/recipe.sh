# libftdi: talks to FTDI's USB chips (FT232, FT2232H, FT232H ...) directly
# through libusb: serial, bit-bang and MPSSE modes, for JTAG and SPI adapters;
# ftdi_eeprom reads and writes the chips' configuration memory.
VERSION=1.5
TARBALL=https://www.intra2net.com/en/developer/libftdi/download/libftdi1-1.5.tar.bz2
SHA256=7c7091e9c86196148bd41177b4590dccb1510bfe6cea5bf7407ff194482eb049
DEPS="libusb libconfuse"
BUILDSYS=cmake
# The C++ wrapper (libftdipp, header files over Boost) and the examples are
# left out.
CMAKE_ARGS_EXTRA=( -DSTATICLIBS=OFF -DFTDIPP=OFF -DBUILD_TESTS=OFF -DEXAMPLES=OFF
  -DPYTHON_BINDINGS=OFF -DDOCUMENTATION=OFF -DFTDI_EEPROM=ON -DLIB_SUFFIX=
  # Found, libintl would be linked in though ftdi_eeprom does not call it.
  -DCMAKE_DISABLE_FIND_PACKAGE_Libintl=ON )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -f "$STAGE$PREFIX/lib/pkgconfig/libftdipp1.pc"
  local f
  for f in LICENSE COPYING.LIB COPYING.GPL; do install -Dm644 "$S/$f" "$STAGE$PREFIX/share/licenses/libftdi/$f"; done
}
