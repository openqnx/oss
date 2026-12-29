"""spidev for QNX: the SpiDev class of the Linux "spidev" module on io-spi.

On Linux the spidev module is a C extension around the ioctls of the kernel's
spidev driver (/dev/spidevB.D). QNX has no such driver: SPI controllers are
served by the io-spi resource manager, one device node per chip select under
/dev/io-spi/, and a client exchanges data with the devctl() commands of the
public header <hw/io-spi.h>. This module gives the same class on top of
them, through ctypes, so that Python code written for spidev runs unchanged:

    import spidev
    spi = spidev.SpiDev()
    spi.open(0, 0)                 # bus 0, device (chip select) 0
    spi.max_speed_hz = 1000000
    spi.mode = 0
    reply = spi.xfer2([0x01, 0x80, 0x00])

=====================  ==================================================
SpiDev                 io-spi
=====================  ==================================================
open(bus, device)      the device node (see device_path())
xfer, xfer2, xfer3,    DCMD_SPI_DATA_XCHNG (full duplex; one exchange keeps
readbytes, writebytes  the chip select active from first to last byte)
mode, bits_per_word,   DCMD_SPI_SET_CONFIG (clock phase and polarity, word
max_speed_hz,          width, clock rate, bit order, chip select polarity);
lsbfirst, cshigh       the values at open() come from DCMD_SPI_GET_DEVINFO
=====================  ==================================================

threewire, loop and no_cs have no io-spi counterpart: they read False and
setting one to True raises OSError(ENOTSUP).
"""

import ctypes
import errno
import os
import struct
import time

__version__ = "1.0"
__all__ = ["SpiDev", "device_path"]

# <hw/io-spi.h>: _DCMD_SPI is _DCMD_MISC (0x05); the size of the structure
# and the direction are part of the command number.
DCMD_SPI_SET_CONFIG = 0x80080511   # __DIOT (_DCMD_SPI, 0x11, spi_cfg_t)
DCMD_SPI_GET_DRVINFO = 0x40200512  # __DIOF (_DCMD_SPI, 0x12, spi_drvinfo_t)
DCMD_SPI_GET_DEVINFO = 0x40240513  # __DIOF (_DCMD_SPI, 0x13, spi_devinfo_t)
DCMD_SPI_DATA_XCHNG = 0xC0040514   # __DIOTF(_DCMD_SPI, 0x14, spi_xchng_t)

SPI_MODE_WORD_WIDTH_MASK = 0xFF
SPI_MODE_CPHA_1 = 1 << 8
SPI_MODE_CPOL_1 = 1 << 9
SPI_MODE_BODER_MSB = 1 << 10
SPI_MODE_CSPOL_HIGH = 1 << 11
_MODE_OWNED = (SPI_MODE_WORD_WIDTH_MASK | SPI_MODE_CPHA_1 | SPI_MODE_CPOL_1
               | SPI_MODE_BODER_MSB | SPI_MODE_CSPOL_HIGH)

_CFG = struct.Struct("=II")              # spi_cfg_t: mode, clock_rate
_DEVINFO = struct.Struct("=i20sIII")     # spi_devinfo_t: devno, name, current_clkrate, cfg
_DRVINFO = struct.Struct("=I20sII")      # spi_drvinfo_t: version, name, feature, verbosity
_XCHNG = struct.Struct("=I")             # spi_xchng_t: nbytes, then the data

IOSPI_DEV_PATH = "/dev/io-spi/"
# The size limit of one xfer()/xfer2() of the Linux module, and the chunk
# size of xfer3() and writebytes2().
BUFSIZ = 4096

_libc = None


def _devctl(fd, dcmd, buf):
    """devctl(fd, dcmd, buf, len(buf), NULL); *buf* is a ctypes buffer that
    the driver may write its answer into. Raises OSError with the error
    number devctl() returned."""
    global _libc
    if _libc is None:
        _libc = ctypes.CDLL(None)
        _libc.devctl.restype = ctypes.c_int
        _libc.devctl.argtypes = [ctypes.c_int, ctypes.c_int, ctypes.c_void_p,
                                 ctypes.c_size_t, ctypes.c_void_p]
    # the command number is an int with the direction in the top bits
    rc = _libc.devctl(fd, ctypes.c_int(dcmd & 0xFFFFFFFF).value, buf, len(buf), None)
    if rc != 0:
        raise OSError(rc, os.strerror(rc))


def device_path(bus, device):
    """The io-spi device node for a bus number and a device (chip select)
    number.

    The names under /dev/io-spi/ come from the driver's configuration file.
    The environment variable SPIDEV_QNX_PATH names them when they differ
    from the layouts tried here: a template with {bus} and {device}, for
    example "/dev/io-spi/spi{bus}/dev{device}".
    """
    template = os.environ.get("SPIDEV_QNX_PATH")
    if template:
        return template.format(bus=bus, device=device)
    candidates = [t.format(bus=bus, device=device) for t in (
        IOSPI_DEV_PATH + "spi{bus}/dev{device}",
        IOSPI_DEV_PATH + "spi{bus}/{device}",
        IOSPI_DEV_PATH + "spi{bus}.{device}",
        IOSPI_DEV_PATH + "spi{bus}dev{device}",
        "/dev/spi{bus}.{device}",
    )]
    for path in candidates:
        if os.path.exists(path):
            return path
    try:
        found = sorted(os.path.join(d, f)
                       for d, _, files in os.walk(IOSPI_DEV_PATH) for f in files)
    except OSError:
        found = []
    raise FileNotFoundError(
        errno.ENOENT,
        "no io-spi device for bus %d device %d (tried %s; present: %s; "
        "set SPIDEV_QNX_PATH)" % (bus, device, ", ".join(candidates),
                                 ", ".join(found) or "none"))


def _byte_list(values):
    """The bytes of a list, tuple, bytes, bytearray or other buffer."""
    if isinstance(values, (bytes, bytearray, memoryview)):
        return bytes(values)
    if isinstance(values, (int, str)):
        raise TypeError("a list of byte values or a buffer is needed, not %s" % type(values).__name__)
    values = list(values)
    for v in values:
        if not isinstance(v, int):
            raise TypeError("Non-Int/Long value in arguments: %r." % (v,))
    # as the C extension: the low 8 bits of each number are sent
    return bytes([v & 0xFF for v in values])


class SpiDev(object):
    """SpiDev([bus], [client]) -> SPI

    Return a new SPI object that is (optionally) connected to the given SPI
    device."""

    def __init__(self, bus=-1, client=-1):
        self._fd = -1
        self._mode = 0
        self._bits = 8
        self._hz = 0
        self._lsbfirst = False
        self._cshigh = False
        self._read0 = False
        self._extra = 0     # mode bits of io-spi this class does not manage
        if bus is not None and bus >= 0:
            self.open(bus, client)

    # -- opening and closing ---------------------------------------------
    def open(self, bus, device):
        """open(bus, device): connect to the given SPI device."""
        self.open_path(device_path(bus, device))

    def open_path(self, path):
        """open_path(path): connect to the io-spi device node *path*."""
        if self._fd >= 0:
            self.close()
        self._fd = os.open(path, os.O_RDWR)
        try:
            buf = ctypes.create_string_buffer(_DEVINFO.size)
            _devctl(self._fd, DCMD_SPI_GET_DEVINFO, buf)
            _, _, _, mode, clock = _DEVINFO.unpack(buf.raw)
        except OSError:
            os.close(self._fd)
            self._fd = -1
            raise
        self._mode = (1 if mode & SPI_MODE_CPHA_1 else 0) | (2 if mode & SPI_MODE_CPOL_1 else 0)
        self._bits = (mode & SPI_MODE_WORD_WIDTH_MASK) or 8
        self._lsbfirst = not (mode & SPI_MODE_BODER_MSB)
        self._cshigh = bool(mode & SPI_MODE_CSPOL_HIGH)
        self._extra = mode & ~_MODE_OWNED
        self._hz = clock

    def close(self):
        """close(): disconnect from the device."""
        if self._fd >= 0:
            fd, self._fd = self._fd, -1
            os.close(fd)

    def fileno(self):
        """fileno() -> the file descriptor of the device."""
        return self._fd

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        self.close()
        return False

    # -- configuration -----------------------------------------------------
    def _check_open(self):
        if self._fd < 0:
            raise OSError(errno.EBADF, "the SPI device is not open")

    def _mode_word(self, bits=None):
        word = (bits or self._bits) | self._extra
        if self._mode & 1:
            word |= SPI_MODE_CPHA_1
        if self._mode & 2:
            word |= SPI_MODE_CPOL_1
        if not self._lsbfirst:
            word |= SPI_MODE_BODER_MSB
        if self._cshigh:
            word |= SPI_MODE_CSPOL_HIGH
        return word

    def _configure(self, hz=None, bits=None):
        if self._fd < 0:
            return      # as on Linux: kept, applied by nothing until open
        buf = ctypes.create_string_buffer(_CFG.pack(self._mode_word(bits), hz or self._hz), _CFG.size)
        _devctl(self._fd, DCMD_SPI_SET_CONFIG, buf)

    def _set(self, name, value):
        old = getattr(self, name)
        setattr(self, name, value)
        try:
            self._configure()
        except OSError:
            setattr(self, name, old)
            raise

    @property
    def mode(self):
        """SPI mode as two bit pattern of clock polarity and phase
        [CPOL|CPHA], min: 0b00 = 0, max: 0b11 = 3"""
        return self._mode

    @mode.setter
    def mode(self, value):
        if not isinstance(value, int) or isinstance(value, bool):
            raise TypeError("The mode attribute must be an integer")
        if not 0 <= value <= 3:
            raise TypeError("The mode attribute must be an integer between 0 and 3.")
        self._set("_mode", value)

    @property
    def bits_per_word(self):
        """bits per word"""
        return self._bits

    @bits_per_word.setter
    def bits_per_word(self, value):
        if not isinstance(value, int) or isinstance(value, bool):
            raise TypeError("The bits_per_word attribute must be an integer")
        if not 8 <= value <= 32:
            raise TypeError("invalid bits_per_word (8 to 32)")
        self._set("_bits", value)

    @property
    def max_speed_hz(self):
        """maximum speed in Hz"""
        return self._hz

    @max_speed_hz.setter
    def max_speed_hz(self, value):
        if not isinstance(value, int) or isinstance(value, bool):
            raise TypeError("The max_speed_hz attribute must be an integer")
        if not 0 < value <= 0xFFFFFFFF:
            raise ValueError("invalid max_speed_hz")
        self._set("_hz", value)

    @property
    def lsbfirst(self):
        """LSB first"""
        return self._lsbfirst

    @lsbfirst.setter
    def lsbfirst(self, value):
        self._set("_lsbfirst", bool(value))

    @property
    def cshigh(self):
        """CS active high"""
        return self._cshigh

    @cshigh.setter
    def cshigh(self, value):
        self._set("_cshigh", bool(value))

    @property
    def read0(self):
        """Read 0 bytes after transfer to lower CS if cshigh == True"""
        return self._read0

    @read0.setter
    def read0(self, value):
        self._read0 = bool(value)

    def _unsupported(name, doc):
        def getter(self):
            return False

        def setter(self, value):
            if value:
                raise OSError(errno.ENOTSUP, "%s is not available with io-spi" % name)
        return property(getter, setter, doc=doc)

    threewire = _unsupported("threewire", "SI/SO signals shared")
    loop = _unsupported("loop", "loopback configuration")
    no_cs = _unsupported("no_cs", "disable chip select")
    del _unsupported

    # -- data ----------------------------------------------------------------
    def _exchange(self, data):
        buf = ctypes.create_string_buffer(_XCHNG.pack(len(data)) + data, _XCHNG.size + len(data))
        _devctl(self._fd, DCMD_SPI_DATA_XCHNG, buf)
        return buf.raw[_XCHNG.size:_XCHNG.size + len(data)]

    def _transfer(self, values, speed_hz=0, delay_usec=0, bits_per_word=0, limit=True):
        self._check_open()
        data = _byte_list(values)
        if not data:
            raise TypeError("Empty argument list.")
        if limit and len(data) > BUFSIZ:
            raise OverflowError("Argument list size exceeds %d bytes." % BUFSIZ)
        if bits_per_word and not 8 <= bits_per_word <= 32:
            raise TypeError("invalid bits_per_word (8 to 32)")
        # a speed or word width for this transfer only
        temporary = (speed_hz and speed_hz != self._hz) or (bits_per_word and bits_per_word != self._bits)
        if temporary:
            self._configure(hz=speed_hz or None, bits=bits_per_word or None)
        try:
            out = bytearray()
            for i in range(0, len(data), BUFSIZ):
                out += self._exchange(data[i:i + BUFSIZ])
        finally:
            if temporary:
                self._configure()
        if delay_usec:
            time.sleep(delay_usec / 1e6)
        return out

    def xfer(self, values, speed_hz=0, delay_usec=0, bits_per_word=0):
        """xfer([values]) -> [values]

        Perform an SPI transaction; the bytes received while the values
        were sent are returned."""
        return list(self._transfer(values, speed_hz, delay_usec, bits_per_word))

    def xfer2(self, values, speed_hz=0, delay_usec=0, bits_per_word=0):
        """xfer2([values]) -> [values]

        Perform an SPI transaction with the chip select held active from
        the first to the last byte."""
        return list(self._transfer(values, speed_hz, delay_usec, bits_per_word))

    def xfer3(self, values, speed_hz=0, delay_usec=0, bits_per_word=0):
        """xfer3([values]) -> (values)

        As xfer2, for any length: the data is exchanged in blocks of 4096
        bytes."""
        return tuple(self._transfer(values, speed_hz, delay_usec, bits_per_word, limit=False))

    def readbytes(self, length):
        """readbytes(len) -> [values]: read len bytes (zeros are sent)."""
        if not isinstance(length, int) or length < 1:
            raise TypeError("readbytes: a length of at least 1")
        return list(self._transfer(bytes(length), limit=False))

    def writebytes(self, values):
        """writebytes([values]): write the bytes, what comes back is dropped."""
        self._transfer(values)

    def writebytes2(self, values):
        """writebytes2(buffer): as writebytes, for any length and any object
        with the buffer interface."""
        self._transfer(values, limit=False)
