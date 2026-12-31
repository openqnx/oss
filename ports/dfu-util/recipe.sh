# dfu-util: loads firmware into devices in USB DFU mode and reads it back
# ("dfu-util -l", "dfu-util -a 0 -D firmware.bin"), STM32's DfuSe included;
# dfu-suffix and dfu-prefix check and write the DFU file suffix and prefixes.
VERSION=0.11
TARBALL=https://downloads.sourceforge.net/project/dfu-util/dfu-util-0.11.tar.gz
SHA256=b4b53ba21a82ef7e3d4c47df2952adf5fa494f499b6b0b57c58c5d04ae8ff19e
# The devices are found through libusb's QNX backend (io-usb-otg). It has no
# device reset ("dfu-util -R", and the way from run-time to DFU mode of devices
# that wait for a reset): dfu-util then says so and the device has to be
# plugged in again.
DEPS="libusb"
BUILDSYS=autotools
# A run test, which cannot run in a cross build; QNX's memcmp() is correct.
CONF_ENV=( ac_cv_func_memcmp_working=yes )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/dfu-util/COPYING"
}
