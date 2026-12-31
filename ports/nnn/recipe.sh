# nnn: a small, fast file manager for the terminal: tabs, bookmarks, filter as
# you type, batch rename, disk usage view.
# It opens files with xdg-open (NNN_OPENER names another program) and uses
# other programs only for single actions: file, tar, sed.
# A directory shown is not refreshed by itself when another program changes it:
# nnn does that with Linux's inotify or the BSDs' kqueue. QNX's inotify needs a
# service to be running, without which nnn would not start; ^L reads the
# directory again.
VERSION=5.3
TARBALL=https://github.com/jarun/nnn/releases/download/v5.3/nnn-v5.3.tar.gz
SHA256=c626d57d0aaa5effe04a7e8c24ec9000bc3aca012461b821ecd3c81f5131bb6d
DEPS="ncurses"
BUILDSYS=custom
do_configure() { cp -a "$S/." "$B/"; }
# The headers of the ncurses this links with are in include/ncursesw; without
# that directory the SDP's own <curses.h> is found, of another ncurses.
# NCURSES_WIDECHAR: nnn sets it for Linux only. regcomp() is in libregex.
# Not in CPPFLAGS: the Makefile adds its own options to that.
_make_nnn() {
  make -C "$B" CC="qcc -V$QCC_TARGET -D_QNX_SOURCE -DNCURSES_WIDECHAR=1 $QNX_PREFIX_MAP_FLAGS" PREFIX="$PREFIX" \
    CFLAGS_CURSES="-I$STAGE_SYSROOT$PREFIX/include/ncursesw -I$STAGE_SYSROOT$PREFIX/include" \
    LDLIBS_CURSES="-L$STAGE_SYSROOT$PREFIX/lib -lncursesw -lregex" "$@"
}
do_build() { _make_nnn nnn; }
do_install() {
  _make_nnn DESTDIR="$STAGE" install
  local d="$STAGE$PREFIX/share" c="$B/misc/auto-completion"
  install -Dm644 "$c/bash/nnn-completion.bash" "$d/bash-completion/completions/nnn"
  install -Dm644 "$c/zsh/_nnn" "$d/zsh/site-functions/_nnn"
  install -Dm644 "$c/fish/nnn.fish" "$d/fish/vendor_completions.d/nnn.fish"
}
