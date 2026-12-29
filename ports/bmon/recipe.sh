# bmon: rates, totals and errors of the network interfaces, as a screen with
# graphs or as text for scripts ("bmon -o ascii", "bmon -o format:fmt=...").
VERSION=5.0; GIT=https://github.com/tgraf/bmon.git; REF=v5.0
DEPS="libconfuse ncurses"
BUILDSYS=autotools
do_patch() { cd "$SRCROOT" && autoreconf -fi; }
# The headers of the ncurses this links with are in include/ncursesw. Without
# that directory the SDP's own <curses.h> is found, whose structures are of
# another size.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
