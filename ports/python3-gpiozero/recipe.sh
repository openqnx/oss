# gpiozero: the GPIO library of Raspberry Pi OS for Python -- LED, PWMLED,
# RGBLED, Button, Buzzer, Motor, Servo, DistanceSensor, MCP3xxx converters
# over SPI, the board classes (LEDBoard, TrafficLights, Robot ...), the
# source/values tools, the internal devices (CPUTemperature, PingServer,
# TimeOfDay ...) and the pinout and pintest commands. Pure Python, built
# from the source distribution because it needs QNX patches.
#
# gpiozero reaches the pins through a "pin factory". Its own factories are
# for Linux (lgpio, RPi.GPIO, pigpio, sysfs/gpiomem); on QNX the factory is
# the python3-gpiozero-qnx component (patches/0001 makes it the default
# there), which drives a Raspberry Pi 5's header pins. The mock factory
# (GPIOZERO_PIN_FACTORY=mock) needs no hardware and works on every target.
# SPI devices use gpiozero's software SPI on the pins (there is no spidev).
#
# Not usable on QNX: LoadAverage (reads Linux's /proc/loadavg; give it a
# load_average_file), and the lgpio, rpigpio, pigpio and native factories.
VERSION=2.0.1.post3
TARBALL=https://files.pythonhosted.org/packages/67/63/864a3c36842cf7b05808aadf906763a024a1b13f2a4c8144e3163de91255/gpiozero-2.0.1.post3.tar.gz
SHA256=745feab6df463ac2e9de10c67e2dd9f396e668ba4e281e92381d6c460100a8f7
DEPS="python3 python3-colorzero"
# Python modules are imported, not linked: what they need is named here.
# The pin factory for real pins (python3-gpiozero-qnx) and the temperature
# files CPUTemperature reads (qnx-sensors' sensorsd) are used when they are
# installed; neither is required to import gpiozero or to use the mock pins.
RUNTIME_DEPS="python3 python3-colorzero"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
# pinout (the board and its header as a diagram) and pintest are console
# scripts of the wheel.
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
