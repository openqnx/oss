# pv: shows the progress of data through a pipe (amount, rate, time left), and
# can limit the rate or count lines.
# -d/--watchfd, which follows the descriptors of another process, reads
# Linux's /proc/<pid>/fdinfo; QNX has nothing like it.
VERSION=1.12.7
TARBALL=https://www.ivarch.com/s/pv-1.12.7.tar.gz
SHA256=5326ed7ee95ef18039390c0b17891ac28985ac7c7a4235070fab767c1fe37bd8
DEPS="ncurses"
BUILDSYS=autotools
# The headers of the ncurses this links with are in include/ncursesw; without
# that directory the SDP's own <term.h> is found, of another ncurses.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
CONF_ARGS_EXTRA=( --disable-nls )
