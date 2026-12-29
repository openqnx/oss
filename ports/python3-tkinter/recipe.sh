# python3-tkinter: Python's _tkinter extension module, which tkinter, turtle
# and IDLE need. The python3 component carries their Python files but is built
# without this module, so that Python itself does not depend on Tk and the X11
# client libraries. The module is compiled here from the same CPython source,
# against the installed python3 headers.
#
# Tk draws through Xlib: a tkinter program needs an X server (Xwayland on a
# Wayland desktop). tkinter.Tcl(), the interpreter alone, needs no display.
#
#   apk add python3-tkinter
#   python3 -m tkinter          # Tk's own demonstration window
#
# Keep the version equal to ports/python3 (test_python3_tkinter checks it).
VERSION=3.14.0
TARBALL=https://www.python.org/ftp/python/3.14.0/Python-3.14.0.tar.xz
SHA256=2299dae542d395ce3883aca00d3c910307cd68e0b2f7336098c8e7b7eee9f3e9
DEPS="python3 tcl tk"
RUNTIME_DEPS="python3 tk"   # tk: the script library Tk_Init reads
BUILDSYS=custom
do_configure() { :; }
do_build() {
  cd "$B" || return 1
  local f CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" CFLAGS="-O2 -D_QNX_SOURCE"
  # WITH_APPINIT: as CPython's own build (Modules/Setup.stdlib.in) has it
  for f in _tkinter tkappinit; do
    $CC $CFLAGS -fPIC -DNDEBUG -DWITH_APPINIT=1 -I"$STAGE_SYSROOT$PREFIX/include" \
      -I"$STAGE_SYSROOT$PREFIX/include/python3.14" -I"$STAGE_SYSROOT$PREFIX/include/python3.14/internal" \
      -c "$S/Modules/$f.c" -o "$f.o" || return 1
  done
  $CC -shared -o _tkinter.cpython-314.so _tkinter.o tkappinit.o \
    -L"$STAGE_SYSROOT$PREFIX/lib" -ltk8.6 -ltcl8.6 || return 1
}
do_install() {
  install -Dm755 "$B/_tkinter.cpython-314.so" "$STAGE$PREFIX/lib/python3.14/lib-dynload/_tkinter.cpython-314.so" || return 1
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/doc/python3-tkinter/LICENSE"
}
