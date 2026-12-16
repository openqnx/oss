# capstone (Python): the Python binding of the Capstone disassembly engine
# -- Cs(arch, mode).disasm() for x86, Arm, AArch64, RISC-V, MIPS, PowerPC,
# SPARC, SystemZ, M68K, BPF, WebAssembly, ..., detail mode (operands,
# registers read and written, groups), the lite disasm_lite(), syntax
# options and skipdata.
# A ctypes binding: it loads libcapstone at import time. The version of
# ports/capstone; LIBCAPSTONE_PATH makes setup.py skip building its own
# copy of the C library (the source distribution carries one), and the
# package loads the ported libcapstone.so.5 from the system's library
# directory (patches/0001). The two are updated together.
# No compiled code of its own, but setup.py tags the wheel with the
# platform (sysconfig of the target, as in scripts/lib/pywheel.sh).
VERSION=5.0.9
TARBALL=https://files.pythonhosted.org/packages/39/01/6516910f546fbb996068207b9dd0229b14bc8dae223114d5e0e27d3cad11/capstone-5.0.9.tar.gz
SHA256=0429af292ddc604d3c9344696807e281d5e728db029f00e6a4ea9e3bff1aac9e
DEPS="python3 capstone"
# The package loads libcapstone.so.5.
RUNTIME_DEPS="python3 capstone"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build" "$S/capstone/lib" "$S/capstone/include"
  LIBCAPSTONE_PATH="$STAGE$PREFIX/lib" qnx_py_wheel
}
# Nothing of the build machine's or a bundled libcapstone in the package.
do_install() {
  qnx_py_install || return 1
  ! ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/capstone/lib" 2>/dev/null | grep -q . || { echo "a bundled libcapstone in the wheel"; return 1; }
}
