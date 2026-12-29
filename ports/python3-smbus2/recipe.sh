# smbus2: I2C and SMBus from Python -- the SMBus class (read_byte_data,
# write_word_data, read_i2c_block_data, i2c_rdwr with i2c_msg, ...), a
# drop-in replacement for the python-smbus module that sensor and display
# libraries are written against. Pure Python.
#
# On QNX it talks to the I2C resource managers (/dev/i2c1 for
# SMBus(1)) with the devctl() commands of <hw/i2c.h>, called through
# ctypes: patches/0001 adds that backend under the unchanged API. Not
# available there: the SMBus block read, the block process call and packet
# error checking (PEC). The process needs access to the device node.
VERSION=0.6.1
TARBALL=https://files.pythonhosted.org/packages/87/37/b3f7b501502c4915ba3819d1dc277bf3f5fae4a9d067caa4f502aaddd889/smbus2-0.6.1.tar.gz
SHA256=2b043372abf8f6029a632c3aab36b641c5d5872b1cbad599fc68e17ac4fd90a5
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
