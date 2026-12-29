# uvloop: a drop-in replacement of the asyncio event loop on libuv
# (uvloop.new_event_loop(), uvloop.run(), uvloop.EventLoopPolicy), several
# times faster than the standard loop for network servers. uvicorn uses it
# when it is installed.
# One Cython extension (uvloop.loop), cross compiled like msgpack's (scripts/lib/pywheel.sh) and
# linked with the staged libuv (ports/libuv, the release uvloop bundles)
# instead of building the bundled copy: build_ext's use-system-libuv
# option, set in setup.cfg because a wheel build passes no options to it.
VERSION=0.24.0
TARBALL=https://files.pythonhosted.org/packages/4f/07/10cae3b876535a0b9d7fedbafb15a25b3c076aad6908cf06810c9447c453/uvloop-0.24.0.tar.gz
SHA256=5249873ab53a31c2593c5edcfe0cbb334c733b3f15740e0b8576bb3b66c7ce3b
DEPS="python3 libuv"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# loop.c is generated again: patches/0001 changes the Cython source.
do_patch() { printf '\n[build_ext]\nuse_system_libuv = 1\n' >> "$SRCROOT/setup.cfg" && rm -f "$SRCROOT/uvloop/loop.c"; }
do_configure() { qnx_py_venv "setuptools>=60" "packaging>=20" "Cython~=3.1"; }
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
