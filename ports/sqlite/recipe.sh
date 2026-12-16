VERSION=3.51.3
# Also linked at run time (found by scripts/gen-dependency-index): zlib
DEPS="zlib"
TARBALL=https://www.sqlite.org/2026/sqlite-autoconf-3510300.tar.gz
SHA256=81f5be397049b0cae1b167f2225af7646fc0f82e4a9b3c48c9ea3a533e21d77a
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --enable-static --disable-readline
                  --disable-editline --enable-threadsafe --enable-session
                  --soname=libsqlite3.so.8
                  --enable-fts3 --enable-fts4 --enable-fts5 --enable-rtree
                  --enable-geopoly )
# The autosetup configure turns no extension on by itself: without the
# --enable-fts*/rtree/geopoly options the 3.51 library had lost FTS3/4/5,
# R-Tree and GEOPOLY, which the 3.47 package (autoconf) had.
# Since 3.48 the tarball's configure is autosetup, not autoconf (it accepts
# the options above); without --soname it gives libsqlite3.so no SONAME at
# all. Every dependent here was linked with libsqlite3.so.8, the name the old
# libtool build gave it on QNX ("legacy" would give Linux's libsqlite3.so.0);
# the Makefile only makes the .so.0 link, so do_install makes the .so.8 one.
# The session extension (with the pre-update hook) and column metadata, as
# Node.js builds its bundled SQLite: node:sqlite calls sqlite3session_*,
# sqlite3changeset_apply and sqlite3_column_origin_name.
CFLAGS_APPEND="-DSQLITE_ENABLE_COLUMN_METADATA"
do_install() {
  make -C "$B" install DESTDIR="$STAGE"
  rm -f "$STAGE$PREFIX/lib/libsqlite3.so.0"
  ln -sf "libsqlite3.so.$VERSION" "$STAGE$PREFIX/lib/libsqlite3.so.8"
}
