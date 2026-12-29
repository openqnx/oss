# spidev-qnx: the "spidev" Python module for QNX -- SPI devices from Python
# with the SpiDev class that libraries for displays, ADCs and radio modules
# (and gpiozero's hardware SPI) are written against:
#
#   import spidev
#   spi = spidev.SpiDev(); spi.open(0, 0)
#   spi.max_speed_hz = 1000000; reply = spi.xfer2([0x01, 0x80, 0x00])
#
# Written for this tree (files/, pure Python). The spidev module of PyPI is
# a C extension around the ioctls of the Linux spidev driver
# (/dev/spidevB.D, SPI_IOC_MESSAGE), which QNX does not have: its SPI
# controllers are served by io-spi, one device node per chip select under
# /dev/io-spi/, with the devctl() commands of the public header
# <hw/io-spi.h>. This module is the same class on top of those commands,
# through ctypes:
#
#   xfer, xfer2, xfer3, readbytes, writebytes    DCMD_SPI_DATA_XCHNG
#   mode, bits_per_word, max_speed_hz,           DCMD_SPI_SET_CONFIG; the
#   lsbfirst, cshigh                             values at open() come from
#                                                DCMD_SPI_GET_DEVINFO
#
# threewire, loop and no_cs have no io-spi counterpart (reading gives
# False, setting True raises an error). The names of the device nodes come
# from the io-spi configuration of the board; open(bus, device) tries the
# usual layouts and SPIDEV_QNX_PATH names another one. The API follows
# spidev 3.8.
VERSION=1.0
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/python3-spidev-qnx/files/." "$SRCROOT/"; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
