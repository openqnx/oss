# protobuf (Python): Protocol Buffers for Python -- messages, the text and
# JSON formats, descriptors -- with its C extension google._upb._message (the
# upb runtime, bundled in the source distribution), cross compiled like
# cffi's (scripts/lib/pywheel.sh). Version 5.29.6 is the Python release of
# the ported protobuf 29.6 (ports/protobuf): code that protoc 29.6 generates
# needs exactly this runtime.
VERSION=5.29.6
TARBALL=https://files.pythonhosted.org/packages/7e/57/394a763c103e0edf87f0938dafcd918d53b4c011dfc5c8ae80f3b0452dbb/protobuf-5.29.6.tar.gz
SHA256=da9ee6a5424b6b30fd5e45c5ea663aef540ca95f9ad99d1e887e819cdf9b8723
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" qnx_py_wheel
}
do_install() { qnx_py_install; }
