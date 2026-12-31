# usbutils: lsusb lists the USB devices with their names ("lsusb") and decodes
# their descriptors ("lsusb -v", "lsusb -d vendor:product", "lsusb -s bus:dev");
# usbhid-dump prints the report descriptors and reports of HID interfaces.
VERSION=020; GIT=https://github.com/gregkh/usbutils.git; REF=v020
BUILDSYS=meson
# libusb finds the devices through the QNX USB stack (io-usb-otg); iconv turns
# the UTF-16 strings of the devices into the locale's encoding. What libusb
# does not report on QNX is missing here too: a device that another driver
# has attached is not listed, and "lsusb -v" gives the negotiated speed as
# "Unknown".
DEPS="libusb libiconv"
# The names of vendors, products and classes are read from hwdata's usb.ids:
# QNX has no udev hardware database (patch 0001).
RUNTIME_DEPS="hwdata"
# Left out, because they only work on Linux: usb-devices and lsusb.py (they
# read the Linux sysfs) and usbreset (usbfs ioctls). "lsusb -t" is built but
# needs the Linux sysfs too: it reports that /sys/bus/usb/devices is missing.
MESON_ARGS_EXTRA=( -Dudev=disabled )
