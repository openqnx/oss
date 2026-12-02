# lmdb: Lightning Memory-Mapped Database, OpenLDAP's embedded key-value store
# (B+tree in a memory-mapped file, ACID transactions, one writer and many
# readers without locks on the read path). Library liblmdb and the tools
# mdb_stat, mdb_copy, mdb_dump, mdb_load.
VERSION=0.9.36; GIT=https://github.com/LMDB/lmdb.git; REF=LMDB_0.9.36
DEPS=""
BUILDSYS=custom
# Upstream's Makefile (libraries/liblmdb) builds an unversioned liblmdb.so
# with the host's gcc. Built here by hand with qcc, with the soname the
# distributions use (liblmdb.so.0).
# 0001: on QNX the data file is as large as the map size from the start
# (mmap() does not map past the end of a file); choose mdb_env_set_mapsize
# with the disk in mind.
# 0002: a write() does not show in an existing mapping of the file on QNX;
# pages are stored through a second, writable mapping instead.
# 0003: the lock file's process-shared mutexes are destroyed before they are
# initialised again (pthread_mutex_init: EEXIST otherwise).
LMDB_TOOLS="mdb_stat mdb_copy mdb_dump mdb_load"

do_configure() { :; }

do_build() {
  cd "$B"
  local L="$S/libraries/liblmdb"
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-O2 -g -W -Wall -Wno-unused-parameter -D_QNX_SOURCE -fPIC -I$L"
  for f in mdb midl; do $CC $CFLAGS -c "$L/$f.c" -o $f.o || return 1; done
  $CC -shared -Wl,-soname,liblmdb.so.0 -o liblmdb.so.0.0.0 mdb.o midl.o || return 1
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs liblmdb.a mdb.o midl.o || return 1
  ln -sf liblmdb.so.0.0.0 liblmdb.so.0; ln -sf liblmdb.so.0.0.0 liblmdb.so
  for t in $LMDB_TOOLS; do $CC $CFLAGS "$L/$t.c" -o $t -L. -llmdb || return 1; done
}

do_install() {
  local L="$S/libraries/liblmdb"
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/include" "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m644 "$B/liblmdb.so.0.0.0" "$B/liblmdb.a" "$STAGE$PREFIX/lib/"
  cp -a "$B/liblmdb.so.0" "$B/liblmdb.so" "$STAGE$PREFIX/lib/"
  install -m644 "$L/lmdb.h" "$STAGE$PREFIX/include/"
  for t in $LMDB_TOOLS; do install -m755 "$B/$t" "$STAGE$PREFIX/bin/"; install -m644 "$L/$t.1" "$STAGE$PREFIX/share/man/man1/"; done
  cat > "$STAGE$PREFIX/lib/pkgconfig/lmdb.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: lmdb
Description: Lightning Memory-Mapped Database
URL: https://www.symas.com/lmdb
Version: $VERSION
Libs: -L\${libdir} -llmdb
Cflags: -I\${includedir}
PC
}
