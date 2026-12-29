# ncurses-ada: AdaCurses, the Ada binding that comes with ncurses (package
# Terminal_Interface.Curses and its Menus, Forms, Panels, Mouse, Text_IO children; project
# "adacurses"). Built from the Ada95 directory of the ncurses release against the installed
# ncurses component, which stays as it is (it is built --without-ada).
#
# License: MIT-X11 (ncurses): no condition for programs that link it.
#
# Same version as ports/ncurses: update both together.
VERSION=6.6
TARBALL=https://ftp.gnu.org/gnu/ncurses/ncurses-6.6.tar.gz
SHA256=355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11
BUILDSYS=custom
DEPS="gnat-runtime gprbuild ncurses"
. "$WS/ports/gprbuild/files/ada-env.sh"

# Ada95/configure and its makefiles look for a native gnatmake or gprbuild. What they do for
# the library: a C program writes the constants of <ncurses.h> as an Ada package, m4 expands
# the package specifications, gnatprep selects the body of the trace package.
do_configure() {
  local A="$S/Ada95" D="$B/ada_src" I="$STAGE_SYSROOT$PREFIX/include" f
  rm -rf "$B" && mkdir -p "$D" && ada_env || return 1
  cp "$A"/src/*.ad[bs] "$A"/src/*.c "$A"/src/*.h "$D" || return 1
  cp "$WS/ports/ncurses-ada/files/adacurses.gpr" "$B" || return 1
  printf '#define %s 1\n' HAVE_INTTYPES_H HAVE_STDINT_H HAVE_STDLIB_H HAVE_NCURSESW_NCURSES_H \
    USE_WIDEC_SUPPORT > "$D/ncurses_cfg.h"
  # gen.c runs on this machine with the staged ncurses headers. It prints macro values and the
  # layout of MEVENT and attr_t: fixed-width and int members, the same on both 64-bit systems.
  gcc -O1 -DHAVE_NCURSESW_NCURSES_H -D_XOPEN_SOURCE_EXTENDED -I"$I/ncursesw" "$A/gen/gen.c" -o "$B/gen" \
    && ( cd "$B" && ./gen '' ) > "$D/terminal_interface-curses_constants.ads" || return 1
  echo "define(OPT_KEY_RESIZE,\`')dnl" > "$B/options.m4"
  for f in "$A"/gen/terminal_interface-curses*.m4; do
    ( cd "$B" && m4 -DNCURSES_EXT_FUNCS=1 -DM4MACRO="$A/gen/normal.m4" "$f" ) \
      | sed '/^-- *-\*- ada -\*-.*/d' > "$D/$(basename "$f" .m4)" || return 1
  done
  $QNX_TRIPLE-gnatprep -DADA_TRACE=FALSE -DPRAGMA_UNREF=TRUE \
    "$A/src/terminal_interface-curses-trace.adb_p" "$D/terminal_interface-curses-trace.adb"
}
do_build() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do
    ada_lib_build $k adacurses.gpr -cargs:C "-I$STAGE_SYSROOT$PREFIX/include/ncursesw" || return 1; done
}
do_install() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do ada_lib_install $k adacurses.gpr --install-name=adacurses || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/ncurses-ada" "$S/COPYING"
  # the sample programs, as source
  install -Dm644 -t "$STAGE$PREFIX/share/examples/adacurses" "$S"/Ada95/samples/*.ad? "$S/Ada95/samples/explain.txt"
}
