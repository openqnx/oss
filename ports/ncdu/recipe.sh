# ncdu: NCurses Disk Usage -- scans a directory tree and shows what takes the
# space in a full-screen browser (sort, descend, delete); "-o" exports a scan
# as JSON and "-f" browses an exported one, so a small target can be scanned
# there and examined elsewhere.
# The 1.x series, which is C and still maintained by its author; ncdu 2.x is
# a rewrite in Zig, and there is no Zig compiler for QNX.
VERSION=1.22
TARBALL=https://dev.yorhel.nl/download/ncdu-1.22.tar.gz
SHA256=0ad6c096dc04d5120581104760c01b8f4e97d4191d6c9ef79654fa3c691a176b
DEPS="ncurses"
BUILDSYS=autotools
# Wide-character ncurses (UTF-8 file names).
CONF_ARGS_EXTRA=( --with-ncursesw )
# ncdu includes <ncurses.h> and takes only the libraries from pkg-config, not
# the include path. This tree's ncurses installs its headers in
# include/ncursesw, so the default search path would end at the SDP's own
# <ncurses.h> (ncurses 6.4, another ABI: non-opaque structures) while linking
# this tree's libncursesw.so.6. Name include/ncursesw first; automake puts
# CPPFLAGS before CFLAGS on the compile line.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -DNCURSES_WIDECHAR -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
