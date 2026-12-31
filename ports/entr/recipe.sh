# entr: runs a command each time one of the files it was told to watch
# changes ("ls *.c | entr make").
# On Linux entr emulates the BSDs' kqueue on top of inotify; QNX has inotify
# too, as libfsnotify and the service fsevmgr, which has to be running on the
# target. patches/0001 covers what differs.
VERSION=5.9; GIT=https://github.com/eradman/entr.git; REF=5.9
BUILDSYS=custom
# The Makefiles are per system and chosen by uname; Linux's is the inotify one.
do_configure() { cp -a "$S/." "$B/" && cd "$B" && TARGET_OS=Linux ./configure; }
_make_entr() {
  make -C "$B" CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CFLAGS="-O2 -Wall $QNX_PREFIX_MAP_FLAGS" \
    LDFLAGS="-lfsnotify" PREFIX="$PREFIX" MANPREFIX="$PREFIX/share/man" "$@"
}
do_build() { _make_entr entr; }
do_install() { _make_entr DESTDIR="$STAGE" install; }
