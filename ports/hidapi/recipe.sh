# hidapi: a C library for talking to USB HID devices (hid_enumerate, hid_open,
# hid_read/hid_write, feature reports), used by OpenOCD, game controller
# libraries and vendor tools.
VERSION=0.16.0; GIT=https://github.com/libusb/hidapi.git; REF=hidapi-0.16.0
# QNX has neither hidraw nor udev: this is hidapi's libusb backend
# (libhidapi-libusb.so), which claims the HID interface through libusb's QNX
# backend (io-usb-otg).
DEPS="libusb"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DHIDAPI_WITH_LIBUSB=ON -DHIDAPI_BUILD_HIDTEST=OFF )
