# libusb-compat: the interface of the old libusb 0.1 (usb.h, libusb.so) on top
# of libusb 1.0, for programs that were never changed to the new one (avrdude's
# drivers for the AVRISP mkII, USBtiny and PICkit). New programs use libusb.
VERSION=0.1.9
TARBALL=https://github.com/libusb/libusb-compat-0.1/releases/download/v0.1.9/libusb-compat-0.1.9.tar.gz
SHA256=b09aa33e943080352041ea3d5ac01fd90ea96e9337212865de0dda776886dbb9
DEPS="libusb"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static --disable-examples-build )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/libusb-compat/LICENSE"
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/libusb-compat/COPYING"
}
