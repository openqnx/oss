# iftop: the bandwidth used on an interface, by pair of hosts, with averages
# over 2, 10 and 40 seconds; as a screen or as text ("iftop -t -s 10").
# 1.0pre4 is named a pre-release, but it is the last release of upstream
# (2014, no 1.0 followed) and the version the major distributions ship; 0.17,
# the last one without "pre", has neither IPv6 nor the text output.
# The capture goes through /dev/bpf, so it needs the rights for that.
VERSION=1.0pre4
TARBALL=https://www.ex-parrot.com/pdw/iftop/download/iftop-1.0pre4.tar.gz
SHA256=f733eeea371a7577f8fe353d86dd88d16f5b2a2e702bd96f5ffb2c197d9b4f97
DEPS="libpcap ncurses"
BUILDSYS=autotools
# configure reads its test programs (config/pthread.c, config/*_ghba_r.c) from
# the directory it runs in; the build directory is another one, so the thread
# check failed and gethostbyaddr_r() would have been missed without a word.
do_patch() {
  cd "$SRCROOT" && sed -i 's|`cat config/|`cat $srcdir/config/|' configure.ac && autoreconf -fi
}
# regcomp() is in libregex on QNX; without it the screen filter ("l") is left
# out, and that branch of ui.c does not even compile.
#
# The headers of the ncurses this links with are in include/ncursesw. Without
# that directory the SDP's own <curses.h> is found, whose structures are of
# another size.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" LIBS="-lregex" )
CONF_ARGS_EXTRA=( --with-libpcap="$STAGE$PREFIX" )
# ui_common.h defines its variables in the header, once per source file.
CFLAGS_APPEND="-fcommon"
