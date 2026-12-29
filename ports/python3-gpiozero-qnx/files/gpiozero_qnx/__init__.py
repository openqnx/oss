# gpiozero_qnx: a gpiozero pin factory for the Raspberry Pi 5 on QNX.
#
# Copyright 2026 openqnx-oss contributors
# SPDX-License-Identifier: BSD-3-Clause

"""
The pin factory gpiozero uses on QNX: the GPIOs of a Raspberry Pi 5's RP1
I/O controller, driven through its registers.

    from gpiozero import LED          # QNXFactory is the default on QNX
    LED(17).blink()

    from gpiozero import Device, Button
    from gpiozero_qnx import QNXFactory
    Device.pin_factory = QNXFactory(simulate=True)   # no board needed
    button = Button(4)
    Device.pin_factory.simulator.drive(4, False)     # "press" it
"""

from .pins import QNXFactory, QNXPin
from .rp1 import SimulatedRP1

__version__ = '1.0'
__all__ = ['QNXFactory', 'QNXPin', 'SimulatedRP1']
