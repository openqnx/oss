# libusb: the C library programs use to find USB devices and talk to them
# from user space (device list, descriptors, control, bulk and interrupt
# transfers).
VERSION=1.0.30; GIT=https://github.com/libusb/libusb.git; REF=v1.0.30
BUILDSYS=autotools
# Upstream has no QNX backend: configure picks its "null" one, with which the
# device list is always empty. Patch 0001 adds a backend on the QNX USB client
# library (libusbdi, the io-usb-otg stack). It uses that library only as the
# public header <sys/usbdi.h> declares it and as the QNX documents describe it
# ("USB Driver Development Kit", "Developing a USB driver for QNX",
# "Utilities Reference"). The client library (libusbdi.so) is loaded at run
# time and only when the USB manager is there: libusb-1.0.so is not linked
# against it and keeps loading on systems without a USB stack.
# Left out because those documents do not describe what they would need
# (LIBUSB_ERROR_NOT_SUPPORTED): isochronous transfers, bulk streams,
# zero-length-packet termination, device reset, hotplug callbacks, kernel
# driver detach/attach. The speed of a device, its port numbers and its parent
# are not reported. A device that another driver has attached is not listed,
# and neither are the root hubs (device number 0).
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-udev --disable-tests
                  --disable-examples )
