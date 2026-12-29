# gpiozero_qnx: the RP1 GPIO registers of a Raspberry Pi 5 on QNX.
#
# Copyright 2026 openqnx-oss contributors
# SPDX-License-Identifier: BSD-3-Clause

"""
The GPIO part of the RP1 I/O controller (Raspberry Pi 5, Compute Module 5,
Pi 500): 54 GPIOs in three banks, each with an IO bank (function select), a
"registered I/O" block (SYS_RIO: output, output enable, synchronised input)
and a pads block (pulls, input enable, output disable).

The register layout is the one of the "RP1 Peripherals" datasheet and of
pinctrl (github.com/raspberrypi/utils, gpiochip_rp1.c). On QNX there is no
GPIO driver between a program and these registers: the BSP's own gpio-rp1
utility maps them with mmap_device_memory(), and so does
:class:`DeviceMemory`. :class:`SimulatedRP1` is a model of the same block for
machines without the chip.
"""

import ctypes
import errno
import mmap
import os

# Where the BCM2712 sees RP1's GPIO block: the PCIe window of RP1's
# peripherals (0x1f_0000_0000) plus io_bank0's offset (0xd0000).
RP1_GPIO_PHYS = 0x1F000D0000
RP1_GPIO_SIZE = 0x30000

NUM_GPIOS = 54
BANK_BASE = (0, 28, 34)          # first GPIO of bank 0, 1, 2
BANK_SIZE = (28, 6, 20)

IO_BANK = (0x00000, 0x04000, 0x08000)
SYS_RIO = (0x10000, 0x14000, 0x18000)
PADS = (0x20000, 0x24000, 0x28000)

# Every register has three write-only aliases next to it.
ALIAS_RW, ALIAS_XOR, ALIAS_SET, ALIAS_CLR = 0x0000, 0x1000, 0x2000, 0x3000
ALIAS_MASK = 0x3000
BLOCK_MASK = 0x3FFF              # one bank's block: 4 x 4 KiB

RIO_OUT, RIO_OE, RIO_IN = 0x0, 0x4, 0x8

CTRL_FSEL_MASK = 0x1F
FSEL_SYS_RIO = 5                 # alternate function 5: software GPIO
FSEL_NULL = 0x1F                 # no function

PADS_OD = 1 << 7                 # output disable
PADS_IE = 1 << 6                 # input enable
PADS_PUE = 1 << 3                # pull up enable
PADS_PDE = 1 << 2                # pull down enable
PADS_RESET = 0x96                # OD, 4 mA, pull down, Schmitt trigger

# QNX <sys/mman.h>; Python's mmap module does not name it.
PROT_NOCACHE = 0x00000800


def bank_of(gpio):
    """(bank, bit) of a GPIO number."""
    if not 0 <= gpio < NUM_GPIOS:
        raise ValueError(f'GPIO{gpio} is not an RP1 GPIO (0..{NUM_GPIOS - 1})')
    bank = 2 if gpio >= BANK_BASE[2] else 1 if gpio >= BANK_BASE[1] else 0
    return bank, gpio - BANK_BASE[bank]


def ctrl_offset(gpio):
    bank, bit = bank_of(gpio)
    return IO_BANK[bank] + bit * 8 + 4


def pads_offset(gpio):
    bank, bit = bank_of(gpio)
    return PADS[bank] + 4 + bit * 4


class DeviceMemory:
    """
    The RP1 GPIO block of the machine, mapped with QNX's
    mmap_device_memory(). The caller needs the right to map physical memory
    (root, or the PROCMGR_AID_MEM_PHYS ability).
    """
    def __init__(self, phys=RP1_GPIO_PHYS, size=RP1_GPIO_SIZE):
        self._addr = None
        self._size = size
        self._libc = libc = ctypes.CDLL(None, use_errno=True)
        try:
            fn = libc.mmap_device_memory
        except AttributeError:
            raise OSError(
                errno.ENOSYS, 'this C library has no mmap_device_memory(): '
                'the RP1 registers can only be mapped on QNX') from None
        fn.restype = ctypes.c_void_p
        fn.argtypes = (ctypes.c_void_p, ctypes.c_size_t, ctypes.c_int,
                       ctypes.c_int, ctypes.c_uint64)
        libc.munmap.restype = ctypes.c_int
        libc.munmap.argtypes = (ctypes.c_void_p, ctypes.c_size_t)
        addr = fn(None, size, mmap.PROT_READ | mmap.PROT_WRITE | PROT_NOCACHE,
                  0, phys)
        if addr is None or addr == ctypes.c_void_p(-1).value:
            err = ctypes.get_errno()
            raise OSError(
                err, f'cannot map the RP1 GPIO registers at {phys:#x} '
                f'({os.strerror(err)}); mapping device memory needs root')
        self._addr = addr
        self._words = (ctypes.c_uint32 * (size // 4)).from_address(addr)

    def close(self):
        if self._addr is not None:
            self._words = None
            self._libc.munmap(self._addr, self._size)
            self._addr = None

    def read(self, offset):
        return self._words[offset >> 2]

    def write(self, offset, value):
        self._words[offset >> 2] = value


class SimulatedRP1:
    """
    A model of the RP1 GPIO block, for machines without the chip (tests, a
    dry run of a script on a PC). It implements what the pin factory uses:
    the set/clear/xor aliases, the function select and pad registers, and
    the synchronised input, which follows the output of a pin driven by
    SYS_RIO, else a level set with :meth:`drive`, else the pad's pull.
    """
    def __init__(self):
        self._regs = {}
        self._external = [None] * NUM_GPIOS
        self.writes = 0
        for gpio in range(NUM_GPIOS):
            self._regs[ctrl_offset(gpio)] = FSEL_NULL
            self._regs[pads_offset(gpio)] = PADS_RESET

    def close(self):
        pass

    def drive(self, gpio, level):
        """
        What the outside world puts on a pin: True/False for a level, None
        for nothing connected (the pad's pull decides).
        """
        bank_of(gpio)
        self._external[gpio] = None if level is None else bool(level)

    def level(self, gpio):
        """The level on the pin itself (whatever the input enable says)."""
        bank, bit = bank_of(gpio)
        fsel = self._regs[ctrl_offset(gpio)] & CTRL_FSEL_MASK
        pads = self._regs[pads_offset(gpio)]
        oe = self._regs.get(SYS_RIO[bank] + RIO_OE, 0) >> bit & 1
        if fsel == FSEL_SYS_RIO and oe and not pads & PADS_OD:
            return bool(self._regs.get(SYS_RIO[bank] + RIO_OUT, 0) >> bit & 1)
        if self._external[gpio] is not None:
            return self._external[gpio]
        return bool(pads & PADS_PUE)

    def read(self, offset):
        base = offset & ~ALIAS_MASK
        for bank in range(3):
            if base == SYS_RIO[bank] + RIO_IN:
                value = 0
                for bit in range(BANK_SIZE[bank]):
                    gpio = BANK_BASE[bank] + bit
                    if (self._regs[pads_offset(gpio)] & PADS_IE
                            and self.level(gpio)):
                        value |= 1 << bit
                return value
        return self._regs.get(base, 0)

    def write(self, offset, value):
        value &= 0xFFFFFFFF
        base = offset & ~ALIAS_MASK
        alias = offset & ALIAS_MASK
        old = self._regs.get(base, 0)
        if alias == ALIAS_SET:
            value = old | value
        elif alias == ALIAS_CLR:
            value = old & ~value
        elif alias == ALIAS_XOR:
            value = old ^ value
        self._regs[base] = value
        self.writes += 1


class RP1GPIO:
    """
    The operations of one RP1 GPIO block, on a :class:`DeviceMemory` or a
    :class:`SimulatedRP1`.
    """
    def __init__(self, memory):
        self.memory = memory

    def close(self):
        if self.memory is not None:
            self.memory.close()
            self.memory = None

    # function select ------------------------------------------------------
    def fsel(self, gpio):
        """The function select value: 0..8, FSEL_SYS_RIO or FSEL_NULL."""
        return self.memory.read(ctrl_offset(gpio)) & CTRL_FSEL_MASK

    def set_fsel(self, gpio, fsel):
        offset = ctrl_offset(gpio)
        ctrl = self.memory.read(offset)
        self.memory.write(offset, (ctrl & ~CTRL_FSEL_MASK) | fsel)
        # the pad: input on for every function, output off for "none"
        pads = self.pads(gpio)
        new = (pads & ~PADS_IE) if fsel == FSEL_NULL else (pads | PADS_IE)
        new = (new | PADS_OD) if fsel == FSEL_NULL else (new & ~PADS_OD)
        if new != pads:
            self.set_pads(gpio, new)

    def pads(self, gpio):
        return self.memory.read(pads_offset(gpio))

    def set_pads(self, gpio, value):
        self.memory.write(pads_offset(gpio), value)

    # direction and level --------------------------------------------------
    def is_output(self, gpio):
        bank, bit = bank_of(gpio)
        return bool(self.memory.read(SYS_RIO[bank] + RIO_OE) >> bit & 1)

    def set_output(self, gpio, enable):
        bank, bit = bank_of(gpio)
        alias = ALIAS_SET if enable else ALIAS_CLR
        self.memory.write(SYS_RIO[bank] + RIO_OE + alias, 1 << bit)

    def drive(self, gpio, level):
        bank, bit = bank_of(gpio)
        alias = ALIAS_SET if level else ALIAS_CLR
        self.memory.write(SYS_RIO[bank] + RIO_OUT + alias, 1 << bit)

    def driven(self, gpio):
        """What the output register holds for the pin."""
        bank, bit = bank_of(gpio)
        return bool(self.memory.read(SYS_RIO[bank] + RIO_OUT) >> bit & 1)

    def level(self, gpio):
        """The level read from the pin."""
        bank, bit = bank_of(gpio)
        return bool(self.memory.read(SYS_RIO[bank] + RIO_IN) >> bit & 1)

    def levels(self, bank):
        """The levels of a whole bank, one bit a pin."""
        return self.memory.read(SYS_RIO[bank] + RIO_IN)

    # pulls ----------------------------------------------------------------
    def pull(self, gpio):
        pads = self.pads(gpio)
        return 'up' if pads & PADS_PUE else 'down' if pads & PADS_PDE \
            else 'floating'

    def set_pull(self, gpio, pull):
        bits = {'up': PADS_PUE, 'down': PADS_PDE, 'floating': 0}[pull]
        pads = self.pads(gpio)
        self.set_pads(gpio, (pads & ~(PADS_PUE | PADS_PDE)) | bits)
