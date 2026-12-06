# gpsd: GPS service daemon -- reads GPS/GNSS receivers on serial ports and serves the fixes to clients over TCP (libgps, gpspipe, gpsdecode, cgps ...). Ported by request; see ports/gpsd/README.md.
VERSION=3.28; GIT=https://gitlab.com/gpsd/gpsd.git; REF=release-3.28
# ncurses: the full-screen clients cgps and gpsmon.
DEPS="ncurses"
BUILDSYS=custom
# gpsd builds with SCons, in a venv of its own (the build machine's Python
# may refuse a pip install outside one), in the source tree.
# Left out: Python modules and the Python clients (gpsfake, xgps, ...; the
# target's Python is another build), Qt bindings, D-Bus export, BlueZ and
# libusb device discovery, systemd socket activation and the Raspberry Pi
# HAT pin magic (Linux only). No shared-memory export: QNX has no System V
# shared memory (sys/shm.h); clients get the fixes over the socket.
# Man pages need asciidoctor.
# target_platform=qnx: no Linux- or BSD-only build flags; the tools come from
# the environment (CC, CXX, AR, SHLINK), as for any cross build.
_gpsd_scons() {
  local v="$BUILD_DIR/host/scons-venv"
  [ -x "$v/bin/scons" ] || { python3 -m venv "$v" && "$v/bin/pip" install -q scons; } || return 1
  # SCons runs the tools with an environment of its own, without the QNX_*
  # variables qcc needs (SDP location, target, licence configuration): hand
  # them over on the tool's command line. Shared libraries link with q++:
  # libgps carries the C++ binding libgpsmm, so it needs the C++ runtime.
  local q="env QNX_HOST=$QNX_HOST QNX_TARGET=$QNX_TARGET QNX_CONFIGURATION=$QNX_CONFIGURATION"
  [ -n "$QNX_CONFIGURATION_EXCLUSIVE" ] && q+=" QNX_CONFIGURATION_EXCLUSIVE=$QNX_CONFIGURATION_EXCLUSIVE"
  q+=" $QNX_HOST/usr/bin"
  ( cd "$S" && CC="$q/qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="$q/q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
      SHLINK="$q/q++ -V${QCC_TARGET}_cxx" AR="$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" STRIP="$QNX_HOST/usr/bin/nto${QNX_CPU}-strip" \
      CPPFLAGS="-I$STAGE_SYSROOT$PREFIX/include -I$STAGE_SYSROOT$PREFIX/include/ncursesw" \
      CFLAGS="$QNX_PREFIX_MAP_FLAGS" CXXFLAGS="$QNX_PREFIX_MAP_FLAGS" \
      LDFLAGS="-L$STAGE_SYSROOT$PREFIX/lib -Wl,-rpath-link,$STAGE_SYSROOT$PREFIX/lib -lsocket -lm" \
      "$v/bin/python" -m SCons -j4 prefix="$PREFIX" target_platform=qnx \
        python=no qt=no xgps=no manbuild=no dbus_export=no shm_export=no bluez=no usb=no systemd=no magic_hat=no \
        ncurses=yes nostrip=yes "$@" )
}
do_build() { _gpsd_scons build; }
do_install() { DESTDIR="$STAGE" _gpsd_scons install; }
