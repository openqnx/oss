# protobuf (Python): Protocol Buffers for Python -- messages, the text and
# JSON formats, descriptors -- with its C extension google._upb._message (the
# upb runtime, bundled in the source distribution), cross compiled like
# cffi's (scripts/lib/pywheel.sh). Version 7.37.1 is the Python release of
# the ported protobuf 37.1 (ports/protobuf): code that protoc 37.1 generates
# needs this runtime (or a newer one of the same major version).
VERSION=7.37.1
TARBALL=https://files.pythonhosted.org/packages/09/7c/fce343fae4aba7b09f027d29c98eb005dc464f7ba12eb3b6b43187c3a178/protobuf-7.37.1.tar.gz
SHA256=31850dc4fd9169be656bcf8f02821cf58f952e50470e5d528490e07d0cdf6019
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
