# MuJS: a small embeddable JavaScript interpreter (ECMAScript 5.1) in
# portable C -- libmujs, the mujs shell and the mujs-pp pretty-printer.
# mpv runs its JavaScript user scripts with it.
VERSION=1.3.7; GIT=https://github.com/ccxvii/mujs.git; REF=1.3.7
# readline: line editing and history in the interactive mujs shell.
DEPS="readline"
BUILDSYS=custom
# Upstream is a plain Makefile that builds inside the source directory with
# the build machine's "cc" and derives the version from "git describe"; the
# same commands are run here for the target, in the build directory:
# one.c (all library sources in one translation unit, as upstream's release
# targets compile it) -> libmujs.so, libmujs.a, mujs, mujs-pp, mujs.pc.
# Upstream's shared library has no soname or version; it gets
# libmujs.so.<major.minor.patch> with the soname libmujs.so.3, the name
# distributions (Debian libmujs3) ship 1.3.x under, so that a program
# linked to it records a plain library name.
# -std=c99 as upstream, with _QNX_SOURCE: strict C99 hides gettimeofday()
# (jsdate.c) and isatty() (main.c) in QNX's headers otherwise.
do_configure() { :; }
do_build() {
  cd "$B" || return 1
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-std=c99 -O2 -Wall -Wextra -Wno-unused-parameter -D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-} -I$S"
  $CC $CFLAGS -fPIC -c "$S/one.c" -o libmujs.pic.o || return 1
  $CC -shared -Wl,-soname,libmujs.so.3 -o "libmujs.so.$VERSION" libmujs.pic.o -lm || return 1
  ln -sf "libmujs.so.$VERSION" libmujs.so.3 && ln -sf "libmujs.so.$VERSION" libmujs.so || return 1
  $CC $CFLAGS -c "$S/one.c" -o libmujs.o || return 1
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs libmujs.a libmujs.o || return 1
  $CC $CFLAGS -DHAVE_READLINE -I"$STAGE_SYSROOT$PREFIX/include" -o mujs "$S/main.c" -L. -lmujs \
    -L"$STAGE_SYSROOT$PREFIX/lib" -Wl,-rpath-link,"$STAGE_SYSROOT$PREFIX/lib" -lreadline -lm || return 1
  $CC $CFLAGS -o mujs-pp "$S/pp.c" -L. -lmujs -lm || return 1
}
do_install() {
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/bin" "$STAGE$PREFIX/include" || return 1
  install -m755 "$B/libmujs.so.$VERSION" "$STAGE$PREFIX/lib/" || return 1
  cp -a "$B/libmujs.so.3" "$B/libmujs.so" "$STAGE$PREFIX/lib/" || return 1
  install -m644 "$B/libmujs.a" "$STAGE$PREFIX/lib/" || return 1
  install -m755 "$B/mujs" "$B/mujs-pp" "$STAGE$PREFIX/bin/" || return 1
  install -m644 "$S/mujs.h" "$STAGE$PREFIX/include/" || return 1
  cat > "$STAGE$PREFIX/lib/pkgconfig/mujs.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: mujs
Description: MuJS embeddable Javascript interpreter
Version: $VERSION
Cflags: -I\${includedir}
Libs: -L\${libdir} -lmujs
Libs.private: -lm
PC
}
