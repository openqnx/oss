# gpiozero_qnx: a gpiozero pin factory for the Raspberry Pi 5 on QNX.
#
# Copyright 2026 openqnx-oss contributors
# SPDX-License-Identifier: BSD-3-Clause

"""
:class:`QNXFactory` and :class:`QNXPin`: gpiozero's pins on the RP1 GPIO
registers (see :mod:`gpiozero_qnx.rp1`).

What Linux's GPIO drivers do for the other factories is done here in the
process itself:

* levels, direction, function select and pulls are register accesses;
* edge detection is a thread that samples the input register (there is no
  GPIO interrupt to wait for), and a second thread that calls the handlers;
* PWM is software PWM, one thread a pin.
"""

import os
import shutil
import subprocess
from queue import Queue, Empty
from threading import Thread, Event, Lock
from time import monotonic

from gpiozero.exc import (
    PinInvalidFunction,
    PinInvalidState,
    PinInvalidPull,
    PinInvalidEdges,
    PinInvalidBounce,
    PinFixedPull,
    PinSetInput,
    PinPWMFixedValue,
    PinUnknownPi,
)
from gpiozero.pins.local import LocalPiFactory, LocalPiPin

from . import rp1

# The boards with an RP1, by the machine name QNX's startup gives them
# (uname -m), and their type in the revision code.
MACHINES = {
    'RaspberryPi5': 0x17,
    'RaspberryPiCM5': 0x18,
    'RaspberryPi500': 0x19,
    'RaspberryPiCM5Lite': 0x1A,
}
SIMULATED_REVISION = 0xC04170        # Raspberry Pi 5, 4 GB, revision 1.0

GET_BOARD_REVISION = 0x00010002      # firmware property tag


def machine_name():
    """The machine name of the board: "RaspberryPi5" on a Raspberry Pi 5."""
    return os.uname().machine


def physical_memory():
    """The machine's memory in bytes (4 GiB when it cannot be asked)."""
    try:
        return os.sysconf('SC_PHYS_PAGES') * os.sysconf('SC_PAGE_SIZE')
    except (ValueError, OSError):
        return 4 << 30


def revision_from_firmware():
    """
    The board's revision code as the firmware reports it, read with the
    vcmailbox command of the raspi-utils package; None when that is not
    installed or the request fails.
    """
    tool = shutil.which('vcmailbox')
    if tool is None:
        return None
    try:
        out = subprocess.run(
            [tool, f'{GET_BOARD_REVISION:#010x}', '4', '0', '0'],
            capture_output=True, text=True, timeout=5, check=True).stdout
        words = [int(w, 16) for w in out.split()]
        # size, response code, tag, buffer size, value length, value, end
        if (len(words) >= 6 and words[1] == 0x80000000
                and words[2] == GET_BOARD_REVISION and words[4] & 0x80000000
                and words[5]):
            return words[5]
    except (OSError, ValueError, subprocess.SubprocessError):
        pass
    return None


def revision_from_machine(machine, memory_bytes):
    """
    A revision code made from what QNX itself knows of the board: its type
    (from the machine name) and its memory size. The PCB revision is not
    known this way and is given as 0 ("1.0"); the manufacturer as Sony UK.
    """
    try:
        model = MACHINES[machine]
    except KeyError:
        raise PinUnknownPi(
            f'"{machine}" is not a board this pin factory knows: it drives '
            f'the RP1 GPIOs of {", ".join(MACHINES)}') from None
    size = 0                           # 0 = 256 MB, 1 = 512 MB, 2 = 1 GB ...
    while size < 7 and (256 << 20 << size) < memory_bytes:
        size += 1
    return 1 << 23 | size << 20 | 4 << 12 | model << 4   # 4 = BCM2712


class QNXFactory(LocalPiFactory):
    """
    Extends :class:`~gpiozero.pins.local.LocalPiFactory`. The pins of a
    Raspberry Pi 5 (Compute Module 5, Pi 500) running QNX, through the RP1
    GPIO registers. It is the "qnx" pin factory (GPIOZERO_PIN_FACTORY=qnx),
    and with the QNX packages of gpiozero the default one.

    The process must be allowed to map device memory (root).

    Edge detection samples the pins every *poll_interval* seconds while a
    pin has a handler, so a pulse shorter than that is not seen. PWM is done
    in software: good for the brightness of an LED or a buzzer's tone, coarse
    for servos.

    A pin that had an alternate function when it was first used (the I2C or
    SPI pins the system's drivers set up) gets that function back when it is
    closed; every other pin is left as an input.

    :param bool simulate:
        Use a model of the registers (:class:`gpiozero_qnx.SimulatedRP1`,
        the factory's :attr:`simulator`) instead of the chip: for tests and
        for trying a script on a machine that is not a Raspberry Pi 5. The
        environment variable GPIOZERO_QNX_SIMULATE=1 does the same.

    :param int revision:
        The board's revision code, when it should not be detected.
        GPIOZERO_QNX_REVISION (hexadecimal) does the same. Detected is: the
        firmware's code when the vcmailbox command is installed, else a code
        made from the machine name and the memory size.

    :param float poll_interval:
        The sampling period of the edge detection, in seconds (default
        0.001, or GPIOZERO_QNX_POLL_INTERVAL).
    """
    def __init__(self, *, simulate=None, revision=None, poll_interval=None,
                 memory=None):
        super().__init__()
        self.gpio = None
        self.simulator = None
        self._watcher = None
        self._watch_lock = Lock()
        if simulate is None:
            simulate = os.environ.get(
                'GPIOZERO_QNX_SIMULATE', '0').lower() not in ('', '0', 'no')
        if revision is None and os.environ.get('GPIOZERO_QNX_REVISION'):
            revision = int(os.environ['GPIOZERO_QNX_REVISION'], 16)
        if poll_interval is None:
            poll_interval = float(
                os.environ.get('GPIOZERO_QNX_POLL_INTERVAL', '0.001'))
        if poll_interval <= 0:
            raise ValueError('poll_interval must be greater than 0')
        self.poll_interval = poll_interval
        self._simulate = bool(simulate) or isinstance(memory, rp1.SimulatedRP1)
        if revision is None and self._simulate:
            revision = SIMULATED_REVISION
        self._revision = revision
        self.pin_class = QNXPin
        # The board is identified before any register is touched: on a
        # machine without an RP1 nothing is mapped.
        self.board_info
        if memory is None:
            memory = rp1.SimulatedRP1() if self._simulate \
                else rp1.DeviceMemory()
        if isinstance(memory, rp1.SimulatedRP1):
            self.simulator = memory
        self.gpio = rp1.RP1GPIO(memory)

    def close(self):
        with self._watch_lock:
            watcher, self._watcher = self._watcher, None
        if watcher is not None:
            watcher.close()
        super().close()
        if self.gpio is not None:
            self.gpio.close()
            self.gpio = None

    def _get_revision(self):
        if self._revision is None:
            # The machine name first: nothing is asked of the firmware of a
            # machine that is not a Raspberry Pi.
            fallback = revision_from_machine(
                machine_name(),
                physical_memory())
            self._revision = revision_from_firmware() or fallback
        return self._revision

    # edge detection -------------------------------------------------------
    def _watch(self, pin):
        with self._watch_lock:
            if self._watcher is None:
                self._watcher = PinWatcher(self)
            self._watcher.add(pin)

    def _unwatch(self, pin):
        with self._watch_lock:
            if self._watcher is not None:
                self._watcher.remove(pin)


class PinWatcher:
    """
    Edge detection for the pins of a factory: one thread samples the input
    registers of the banks that have watched pins, a second one calls the
    pins' handlers, so that a slow handler does not stop the sampling.
    """
    def __init__(self, factory):
        self._factory = factory
        self._pins = {}                  # gpio number -> (pin, last level)
        self._lock = Lock()
        self._queue = Queue()
        self._stop = Event()
        self._sampler = Thread(
            target=self._sample, name='gpiozero-qnx-sample', daemon=True)
        self._dispatcher = Thread(
            target=self._dispatch, name='gpiozero-qnx-dispatch', daemon=True)
        self._sampler.start()
        self._dispatcher.start()

    def close(self):
        self._stop.set()
        self._queue.put(None)
        for thread in (self._sampler, self._dispatcher):
            thread.join(2)

    def add(self, pin):
        with self._lock:
            self._pins[pin._number] = [pin, self._factory.gpio.level(pin._number)]

    def remove(self, pin):
        with self._lock:
            self._pins.pop(pin._number, None)

    def _sample(self):
        gpio = self._factory.gpio
        while not self._stop.wait(self._factory.poll_interval):
            with self._lock:
                if not self._pins:
                    continue
                ticks = monotonic()
                levels = {}
                for number, entry in self._pins.items():
                    bank, bit = rp1.bank_of(number)
                    if bank not in levels:
                        levels[bank] = gpio.levels(bank)
                    level = bool(levels[bank] >> bit & 1)
                    if level != entry[1]:
                        entry[1] = level
                        self._queue.put((entry[0], ticks, level))

    def _dispatch(self):
        while not self._stop.is_set():
            try:
                item = self._queue.get(timeout=0.5)
            except Empty:
                continue
            if item is None:
                break
            pin, ticks, level = item
            pin._edge(ticks, level)


class SoftwarePWM(Thread):
    """Software PWM on one pin: high for duty/frequency, low for the rest."""
    def __init__(self, gpio, number, frequency):
        super().__init__(name=f'gpiozero-qnx-pwm{number}', daemon=True)
        self._gpio = gpio
        self._number = number
        self._stop_event = Event()
        self.frequency = frequency
        self.duty_cycle = 0.0
        gpio.drive(number, False)
        self.start()

    def stop(self):
        self._stop_event.set()
        self.join(2)
        self._gpio.drive(self._number, False)

    def run(self):
        wait = self._stop_event.wait
        drive = self._gpio.drive
        number = self._number
        while not self._stop_event.is_set():
            period = 1.0 / self.frequency
            duty = self.duty_cycle
            if duty <= 0.0:
                drive(number, False)
                wait(period)
            elif duty >= 1.0:
                drive(number, True)
                wait(period)
            else:
                drive(number, True)
                if wait(period * duty):
                    break
                drive(number, False)
                wait(period * (1.0 - duty))


class QNXPin(LocalPiPin):
    """
    Extends :class:`~gpiozero.pins.local.LocalPiPin`. A GPIO of the RP1; see
    :class:`QNXFactory`.
    """
    GPIO_PULLS = ('up', 'down', 'floating')
    GPIO_EDGES = ('both', 'rising', 'falling', 'none')

    def __init__(self, factory, info):
        super().__init__(factory, info)
        gpio = factory.gpio
        # How the pin was found: an alternate function is given back by
        # close().
        self._found_fsel = gpio.fsel(self._number)
        self._found_pads = gpio.pads(self._number)
        self._pwm = None
        self._bounce = None
        self._edges = 'both'
        self._last_call = None
        self._pull = info.pull or 'floating'
        gpio.set_pull(self._number, self._pull)
        gpio.set_output(self._number, False)
        gpio.set_fsel(self._number, rp1.FSEL_SYS_RIO)

    def close(self):
        self.frequency = None
        self.when_changed = None
        gpio = self.factory.gpio
        if gpio is None:
            return
        gpio.set_output(self._number, False)
        if self._found_fsel not in (rp1.FSEL_SYS_RIO, rp1.FSEL_NULL):
            gpio.set_pads(self._number, self._found_pads)
            gpio.set_fsel(self._number, self._found_fsel)
        else:
            gpio.set_pull(self._number, self.info.pull or 'floating')

    # function ------------------------------------------------------------
    def output_with_state(self, state):
        # the level first, then the driver: no glitch
        gpio = self.factory.gpio
        self.frequency = None
        gpio.drive(self._number, bool(state))
        self._pull = 'floating'
        gpio.set_pull(self._number, 'floating')
        gpio.set_output(self._number, True)
        gpio.set_fsel(self._number, rp1.FSEL_SYS_RIO)

    def input_with_pull(self, pull):
        if pull not in self.GPIO_PULLS:
            raise PinInvalidPull(f'invalid pull "{pull}" for pin {self!r}')
        if self.info.pull and pull != self.info.pull:
            raise PinFixedPull(f'{self!r} has a fixed pull resistor')
        gpio = self.factory.gpio
        self.frequency = None
        gpio.set_output(self._number, False)
        gpio.set_pull(self._number, pull)
        gpio.set_fsel(self._number, rp1.FSEL_SYS_RIO)
        self._pull = pull

    def _get_function(self):
        gpio = self.factory.gpio
        fsel = gpio.fsel(self._number)
        if fsel == rp1.FSEL_SYS_RIO:
            return 'output' if gpio.is_output(self._number) else 'input'
        if fsel == rp1.FSEL_NULL:
            return 'none'
        return f'alt{fsel}'

    def _set_function(self, value):
        if value == 'input':
            self.input_with_pull(self._pull)
        elif value == 'output':
            self.output_with_state(self.factory.gpio.driven(self._number))
        else:
            raise PinInvalidFunction(
                f'invalid function "{value}" for pin {self!r}')

    # state ---------------------------------------------------------------
    def _get_state(self):
        if self._pwm is not None:
            return self._pwm.duty_cycle
        return int(self.factory.gpio.level(self._number))

    def _set_state(self, value):
        if self._pwm is not None:
            try:
                value = float(value)
            except (TypeError, ValueError):
                value = -1.0
            if not 0.0 <= value <= 1.0:
                raise PinInvalidState(
                    f'invalid state "{value}" for pin {self!r}')
            self._pwm.duty_cycle = value
            return
        if self.function != 'output':
            raise PinSetInput(f'cannot set state of pin {self!r}')
        if value not in (0, 1, False, True):
            raise PinInvalidState(f'invalid state "{value}" for pin {self!r}')
        self.factory.gpio.drive(self._number, bool(value))

    # pull ----------------------------------------------------------------
    def _get_pull(self):
        return self._pull

    def _set_pull(self, value):
        if self.function != 'input':
            raise PinFixedPull(f'cannot set pull on non-input pin {self!r}')
        if value not in self.GPIO_PULLS:
            raise PinInvalidPull(f'invalid pull "{value}" for pin {self!r}')
        if self.info.pull and value != self.info.pull:
            raise PinFixedPull(f'{self!r} has a fixed pull resistor')
        self.factory.gpio.set_pull(self._number, value)
        self._pull = value

    # PWM -----------------------------------------------------------------
    def _get_frequency(self):
        return None if self._pwm is None else self._pwm.frequency

    def _set_frequency(self, value):
        if value is None:
            if self._pwm is not None:
                self._pwm.stop()
                self._pwm = None
            return
        value = float(value)
        if value <= 0:
            raise PinPWMFixedValue(
                f'invalid PWM frequency {value} for pin {self!r}')
        if self._pwm is not None:
            self._pwm.frequency = value
            return
        if self.function != 'output':
            raise PinPWMFixedValue(
                f'cannot start PWM on pin {self!r}: it is not an output')
        self._pwm = SoftwarePWM(self.factory.gpio, self._number, value)

    # edges ---------------------------------------------------------------
    def _get_bounce(self):
        return self._bounce

    def _set_bounce(self, value):
        if value is not None:
            value = float(value)
            if value < 0:
                raise PinInvalidBounce('bounce must be 0 or greater')
        self._bounce = value

    def _get_edges(self):
        return self._edges

    def _set_edges(self, value):
        if value not in self.GPIO_EDGES:
            raise PinInvalidEdges(
                f'invalid edge specification "{value}" for pin {self!r}')
        self._edges = value

    def _enable_event_detect(self):
        self._last_call = None
        self.factory._watch(self)

    def _disable_event_detect(self):
        self.factory._unwatch(self)

    def _edge(self, ticks, level):
        """Called by the watcher's dispatch thread for every level change."""
        edges = self._edges
        if edges == 'none' or (edges == 'rising' and not level) \
                or (edges == 'falling' and level):
            return
        if (self._bounce is not None and self._last_call is not None
                and self.factory.ticks_diff(ticks, self._last_call)
                <= self._bounce):
            return
        self._last_call = ticks
        if self._when_changed is not None:
            self._call_when_changed(ticks, int(level))
