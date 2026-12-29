# pymodbus: Modbus for Python -- asynchronous and synchronous clients and
# servers for Modbus TCP, TLS, UDP and serial RTU/ASCII, the data store
# classes of a server, and the payload helpers. The C counterpart is
# ports/libmodbus. Pure Python: the published wheel is platform independent,
# so it is installed as released (see scripts/lib/pywheel.sh).
# The serial transports need pyserial (ports/python3-pyserial, the "serial"
# extra). The simulator's web interface needs aiohttp (the "simulator"
# extra), which this component does not depend on: its command,
# pymodbus.simulator, is not installed (python3 -m
# pymodbus.server.simulator.main starts it where aiohttp is installed).
VERSION=3.17.0
TARBALL=https://files.pythonhosted.org/packages/b6/aa/3bae44d65dfec9dd547ff31da6ae5f86867b717c6b0ebb49a5c71562bb67/pymodbus-3.17.0-py3-none-any.whl
SHA256=92f26f6e7b3a1322b37e15c0a824e5a5d3eb193a146ca7314c354b3ac777e090
DEPS="python3 python3-pyserial"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-pyserial"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
