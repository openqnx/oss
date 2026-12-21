# xterm: the X terminal emulator (VT102/VT220/VT420 and xterm control sequences,
# 256 and direct colour, Unicode, sixel graphics, Tektronix 4014).
VERSION=414
# Release tarball, signed by its author (xterm-414.tgz.asc, key 1988 2D92 DDA4
# C400 C22C 0D56 CC2A F447 2167 BE03, Thomas E. Dickey; Good signature 2026-12-21).
TARBALL=https://invisible-island.net/archives/xterm/xterm-414.tgz
SHA256=1c51b31fa05e07cc4d9f18d72b1ceb5cb7bebb6575118f99e6fe2539467ad2b4
# libxaw: xterm's menus and scrollbar are Athena widgets (configure stops without them).
# libxft/fontconfig/freetype: anti-aliased TrueType fonts (-fa); libxpm: the colour icon;
# libxinerama: maximizing to one monitor; ncurses: the terminal database. The
# terminfo entries xterm sets $TERM to (xterm, xterm-256color) come with ncurses.
DEPS="libx11 libxt libxmu libxaw libxpm libxft libxext libxrender libxinerama libice libsm fontconfig freetype ncurses xorgproto"
BUILDSYS=autotools
# --disable-setuid/--disable-setgid, --without-utempter: an ordinary 0755
# program. xterm needs privileges only to write utmp/lastlog login records,
# and QNX 8 has no utmpx (configure: "utmp implementation... no"). It opens
# its pseudo-terminal with upstream's QNX Neutrino code path: the first free
# /dev/ptyXX master of devc-pty and its /dev/ttyXX slave.
# --with-app-defaults: where libXt looks for resource files (ports/libxt,
# $PREFIX/share/X11/app-defaults); XTerm and UXTerm's menus and fonts come from there.
# Icons to $PREFIX/share/pixmaps (configure would otherwise look at the build machine).
# --disable-luit: no luit program here; for non-UTF-8 locales xterm uses its
# own 8-bit handling. UTF-8 (uxterm, or a UTF-8 locale) needs no filter.
CONF_ARGS_EXTRA=( --disable-setuid --disable-setgid --without-utempter
                  --with-app-defaults="$PREFIX/share/X11/app-defaults"
                  --with-icondir="$PREFIX/share/icons" --with-pixmapdir="$PREFIX/share/pixmaps"
                  --disable-luit --disable-narrowproto )
# --disable-narrowproto: configure picks narrow X prototypes from the *build*
# machine's config.guess (linux-gnu: yes). The X libraries here are compiled on
# and for QNX, where <X11/Xfuncproto.h> sets NARROWPROTO only for Linux/BSD, so
# they use wide prototypes (float passed as double, ...). xterm must match, or
# XawScrollbarSetThumb() gets garbage and the scrollbar does not work -- the
# failure upstream's configure comment warns about.
# The terminal library: configure's run test for a "full" tgetent() (one that
# returns the termcap text) cannot run in a cross build, and its list starts
# with termcap -- the SDP's own libtermcap would be taken. ncurses' tgetent()
# is terminfo-based, which configure records as USE_TERMINFO, as it does on a
# native Linux build against ncurses.
CONF_ENV=( cf_cv_lib_tgetent=no cf_cv_lib_part_tgetent=-lncursesw )
# make install: xterm, resize, uxterm and koi8rxterm, man pages, app-defaults,
# icons. The desktop entries upstream installs only through desktop-file-install,
# into the prefix of the build machine's copy of that tool; install them directly.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/share/applications"
  install -m 0644 "$S/xterm.desktop" "$S/uxterm.desktop" "$STAGE$PREFIX/share/applications/"
}
