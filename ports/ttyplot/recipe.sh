# ttyplot: a scrolling graph in the terminal of the numbers it reads from
# standard input -- a temperature (qnx-sensors), a counter (-r shows its
# rate), two lines (-2).
VERSION=1.9.1; GIT=https://github.com/tenox7/ttyplot.git; REF=1.9.1
DEPS="ncurses"
BUILDSYS=custom
# include/ncursesw first: the SDP's own <ncurses.h> has a smaller cchar_t than
# the library this links with, which then wrote past it (stack smashing).
do_build() {
  cp -a "$S/." "$B/" && cd "$B" && \
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -Wextra $QNX_PREFIX_MAP_FLAGS -DVERSION_STR="\"$VERSION\"" \
    -I"$STAGE$PREFIX/include/ncursesw" -I"$STAGE$PREFIX/include" -o ttyplot ttyplot.c -L"$STAGE$PREFIX/lib" -lncursesw -lm
}
do_install() {
  install -Dm755 "$B/ttyplot" "$STAGE$PREFIX/bin/ttyplot" && \
  install -Dm644 "$B/ttyplot.1" "$STAGE$PREFIX/share/man/man1/ttyplot.1"
}
