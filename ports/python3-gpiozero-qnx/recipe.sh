# gpiozero-qnx: the pin factory gpiozero uses on QNX -- the header pins of a
# Raspberry Pi 5 (Compute Module 5, Pi 500) from Python:
#
#   from gpiozero import LED, Button
#   led = LED(17); Button(4).when_pressed = led.toggle
#
# Written for this tree (files/, pure Python). On Linux gpiozero reaches the
# pins through kernel GPIO drivers (gpiochip character devices, /dev/gpiomem,
# sysfs); the QNX BSP of the Raspberry Pi 5 has no GPIO resource manager --
# its own gpio-rp1 utility maps the registers of the RP1 I/O controller with
# mmap_device_memory() -- and this factory does the same through ctypes:
#
#   levels, direction, pulls, function select   register accesses (SYS_RIO,
#                                               pads, IO bank; layout of the
#                                               RP1 datasheet and of pinctrl)
#   edge detection (when_pressed ...)           a thread samples the input
#                                               register every millisecond
#   PWM (PWMLED, Servo, Buzzer tones)           software PWM, one thread a pin
#   board information (pinout, pi_info)         the firmware's revision code
#                                               when raspi-utils' vcmailbox
#                                               is installed, else made from
#                                               the machine name and memory
#
# It registers as the "qnx" entry point of gpiozero's pin factories
# (GPIOZERO_PIN_FACTORY=qnx); python3-gpiozero's patches/0001 makes it the
# default on QNX. QNXFactory(simulate=True), or GPIOZERO_QNX_SIMULATE=1,
# runs the same code on a model of the registers, on any machine.
#
# The process needs the right to map device memory (root). A pin that had
# an alternate function when it was taken (I2C, SPI, UART set up at boot)
# gets it back when it is closed. Not done: GPIO interrupts, RP1's hardware
# PWM, and the SoC's own GPIOs (the BSP's gpio-bcm / gpio-aon-bcm).
VERSION=1.0
DEPS="python3 python3-gpiozero"
# Python modules are imported, not linked: what they need is named here.
# raspi-utils (vcmailbox) is used when installed, for the exact board
# revision.
RUNTIME_DEPS="python3 python3-gpiozero"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/python3-gpiozero-qnx/files/." "$SRCROOT/"; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
