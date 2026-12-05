# psychrolib: psychrometric functions (properties of moist air: dew point, wet bulb,
# humidity ratio, enthalpy, ...) in SI and IP units -- the C version of PsychroLib.
# Upstream ships one C file and its header and no build files: it is compiled here
# into a shared library, libpsychrolib.so.<major>, with the header in include/.
# The other language versions (Python, Fortran, JavaScript, ...) are not installed.
VERSION=2.5.0; GIT=https://github.com/psychrometrics/psychrolib.git; REF=2.5.0
DEPS=""
BUILDSYS=custom
do_build() {
  mkdir -p "$B" && cd "$B" || return 1
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  $CC -O2 -fPIC -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS -c "$S/src/c/psychrolib.c" -o psychrolib.o || return 1
  $CC -shared -Wl,-soname,libpsychrolib.so.2 -o libpsychrolib.so.$VERSION psychrolib.o -lm || return 1
  ln -sfn libpsychrolib.so.$VERSION libpsychrolib.so.2 && ln -sfn libpsychrolib.so.2 libpsychrolib.so
}
do_install() {
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include"
  install -m755 "$B/libpsychrolib.so.$VERSION" "$STAGE$PREFIX/lib/"
  cp -a "$B/libpsychrolib.so.2" "$B/libpsychrolib.so" "$STAGE$PREFIX/lib/"
  install -m644 "$S/src/c/psychrolib.h" "$STAGE$PREFIX/include/"
}
