# mtr: traceroute and ping in one program; the loss and round-trip times of
# every router on the way to a host, as a live screen, a report, or CSV, JSON,
# XML and raw output, over ICMP, UDP or TCP and IPv4 or IPv6.
# This package has the terminal program; ports/mtr-gtk has the window.
#
# mtr sends nothing itself: it starts mtr-packet, which opens the raw sockets.
# QNX 8's io-sock is FreeBSD's network stack, where raw sockets work the way
# mtr-packet uses them (the kernel writes the IP header, and received IPv4
# packets come with theirs), except for one rule about bind(): patches/0001.
# Raw sockets need root.
VERSION=0.97; GIT=https://github.com/traviscross/mtr.git; REF=v0.97
DEPS="ncurses jansson"
BUILDSYS=autotools
# The version comes from "git describe"; name the release instead, so that a
# patched or a downloaded tree says 0.97 as well.
do_patch() { echo "$VERSION" > "$SRCROOT/.tarball-version"; }
# The headers of the ncurses this links with are in include/ncursesw. Without
# that directory the SDP's own <curses.h> is found, whose structures are of
# another size.
# _XOPEN_SOURCE_EXTENDED: ncurses declares addwstr(), which the braille graphs
# use, only when it is asked for the wide-character functions; glibc's
# _GNU_SOURCE does that by itself, _QNX_SOURCE does not.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -D_XOPEN_SOURCE_EXTENDED=1 -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
# Both programs in bin: mtr finds mtr-packet through PATH or in its own
# directory, and sbin is not in every PATH.
CONF_ARGS_EXTRA=( --without-gtk --sbindir="$PREFIX/bin"
                  --with-bashcompletiondir="$PREFIX/share/bash-completion/completions" )
# make install ends with a hook that gives mtr-packet a file capability or
# makes it set-user-ID root. The package installs a normal program (run mtr as
# root; set the bit yourself to let other users run it, see upstream's
# SECURITY file: mtr-packet gives up its rights after opening the sockets).
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  chmod 755 "$STAGE$PREFIX/bin/mtr-packet"
  if command -v setcap >/dev/null; then setcap -r "$STAGE$PREFIX/bin/mtr-packet" 2>/dev/null || true; fi
}
