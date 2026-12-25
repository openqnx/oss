# lmdb: Lightning Memory-Mapped Database, OpenLDAP's embedded key-value store
# (B+tree in a memory-mapped file, ACID transactions, one writer and many
# readers without locks on the read path). Library liblmdb and the tools
# mdb_stat, mdb_copy, mdb_dump, mdb_load, mdb_drop.
# 1.0 changed the file format: a 0.9 environment is not opened (MDB_VERSION_MISMATCH);
# export it with the 0.9 mdb_dump and import it with mdb_load (upstream upgrading.doc).
VERSION=1.0.2; GIT=https://github.com/LMDB/lmdb.git; REF=LMDB_1.0.2
DEPS=""
BUILDSYS=custom
# Upstream's Makefile (libraries/liblmdb) builds with the host's gcc. Built
# here by hand with qcc, with the names that Makefile gives since 1.0
# (liblmdb.so.1.0, soname liblmdb.so.1; 0.9 was liblmdb.so.0 here). module.c
# (mdb_modload: loads a checksum/encryption module with dlopen) is part of the
# library since 1.0. Upstream's sample module crypto.lm (libsodium) is not
# built by its 'all' target either.
# 0001: on QNX the data file is as large as the map size from the start
# (mmap() does not map past the end of a file); choose mdb_env_set_mapsize
# with the disk in mind.
# 0002: a write() does not show in an existing mapping of the file on QNX;
# pages are stored through a second, writable mapping instead.
# 0003: the lock file's process-shared mutexes are destroyed before they are
# initialised again (pthread_mutex_init: EEXIST otherwise).
LMDB_TOOLS="mdb_stat mdb_copy mdb_dump mdb_load mdb_drop"

do_configure() { :; }

do_build() {
  cd "$B"
  local L="$S/libraries/liblmdb"
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-O2 -g -W -Wall -Wno-unused-parameter -D_QNX_SOURCE -fPIC -I$L"
  for f in mdb midl module; do $CC $CFLAGS -c "$L/$f.c" -o $f.o || return 1; done
  $CC -shared -Wl,-soname,liblmdb.so.1 -o liblmdb.so.1.0 mdb.o midl.o module.o || return 1
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs liblmdb.a mdb.o midl.o module.o || return 1
  ln -sf liblmdb.so.1.0 liblmdb.so.1; ln -sf liblmdb.so.1.0 liblmdb.so
  for t in $LMDB_TOOLS; do $CC $CFLAGS "$L/$t.c" -o $t -L. -llmdb || return 1; done
}

do_install() {
  local L="$S/libraries/liblmdb"
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/include" "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m644 "$B/liblmdb.so.1.0" "$B/liblmdb.a" "$STAGE$PREFIX/lib/"
  cp -a "$B/liblmdb.so.1" "$B/liblmdb.so" "$STAGE$PREFIX/lib/"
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
