# mtr-gtk: the GTK 3 window of mtr, as the program xmtr.
# A package of its own, as the distributions do it: one mtr with both would
# pull GTK into every terminal system, and it would open the window instead of
# the terminal screen whenever a display is there.
VERSION=0.97
# The mtr component's source tree is shared (its patches are applied there).
SRCROOT="$SRC_DIR/mtr"
DEPS="gtk3 glib jansson ncurses mtr"
# mtr-packet, which sends the probes, and the manual pages are in mtr.
RUNTIME_DEPS="mtr"
BUILDSYS=autotools
# See ports/mtr for the ncurses headers and the wide-character functions.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -D_XOPEN_SOURCE_EXTENDED=1 -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
CONF_ARGS_EXTRA=( --with-gtk --sbindir="$PREFIX/bin" --disable-bash-completion )
do_build() { grep -q '^#define HAVE_GTK3 1' "$B/config.h" && make -C "$B" -j"$(nproc)" mtr; }
# Only what mtr does not install; the menu entry starts xmtr.
do_install() {
  local d="$STAGE$PREFIX"
  install -d "$d/bin" "$d/share/applications" "$d/share/icons/hicolor/48x48/apps"
  install -m755 "$B/mtr" "$d/bin/xmtr" || return 1
  sed 's/^Exec=mtr --gtk/Exec=xmtr/' "$S/data/mtr.desktop" > "$d/share/applications/xmtr.desktop"
  grep -q '^Exec=xmtr$' "$d/share/applications/xmtr.desktop" || return 1
  install -m644 "$S/img/mtr.png" "$d/share/icons/hicolor/48x48/apps/mtr.png"
}
