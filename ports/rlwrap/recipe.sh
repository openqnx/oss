# rlwrap: gives any command that reads lines from the terminal the line
# editing, history and completion of GNU readline ("rlwrap ksh").
# The filters in share/rlwrap/filters (-z) are Perl and Python programs; they
# need the perl or python3 package, rlwrap itself does not.
VERSION=0.48
TARBALL=https://github.com/hanslub42/rlwrap/releases/download/v0.48/rlwrap-0.48.tar.gz
SHA256=cdf69074a216a8284574dddd145dd046c904ad5330a616e0eed53c9043f2ecbc
DEPS="readline ncurses"
BUILDSYS=autotools
# libptytty is a library of rxvt-unicode for systems without a common way to
# open a pseudo terminal; openpty() is in QNX's libc.
CONF_ARGS_EXTRA=( --without-libptytty )
# The headers of the ncurses this links with are in include/ncursesw; without
# that directory the SDP's own <curses.h> is found, of another ncurses.
# regexec() is in libregex.
CONF_ENV=( LIBS="-lregex" CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
