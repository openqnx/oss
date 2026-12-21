# dialog: text-mode dialog boxes from shell scripts (menu, checklist,
# radiolist, inputbox, msgbox, yesno, gauge, form, ...) in the style of the
# Linux kernel's menuconfig, plus libdialog and its headers for C programs.
# Thomas E. Dickey's dialog; the tarball is signed by the author (key
# 19882D92DDA4C400C22C0D56CC2AF4472167BE03, checked when it was pinned).
VERSION=1.3-20260721
TARBALL=https://invisible-island.net/archives/dialog/dialog-1.3-20260721.tgz
SHA256=62bdf59057d4f760a1cc2217827f07887b4a3eebf694c25eacd4803d2171cdc6
DEPS="ncurses"
BUILDSYS=autotools
# --with-ncursesw --enable-widec: this tree's wide-character ncurses, so
# UTF-8 labels (Korean, say) are laid out by display width, not by bytes.
# --with-shared: libdialog.so for C programs, the repository's usual form
# (patches/0001 gives it an soname on QNX).
# --enable-pc-files: dialog.pc next to ncurses' own .pc files; the directory
# is the target path, make install puts DESTDIR in front.
# --disable-rpath-hack: configure would otherwise add -Wl,-rpath for every
# library directory it found outside the default search path -- here the
# staging tree of the build machine, which does not exist on a target.
# --disable-nls: dialog's own button and help texts stay English (every one
# of them can be set from the command line: --ok-label, --exit-label, ...);
# gettext would add libintl for these few strings only.
CONF_ARGS_EXTRA=( --with-ncursesw --enable-widec --with-shared
                  --enable-pc-files --with-pkg-config-libdir="$PREFIX/lib/pkgconfig"
                  --disable-rpath-hack --disable-nls )
# The SDP ships an ncurses of its own (6.4, another ABI) in usr/include; this
# tree's headers are in include/ncursesw. Name that directory first, so the
# headers configure probes and the compiler sees are the ones of the library
# that is linked (as for ncdu).
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -DNCURSES_WIDECHAR -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
# "make install" installs only the program and its manual page; install-full
# adds libdialog, its headers, dialog-config and dialog.pc -- but only the
# file libdialog.so.<release> (1.3): the links to it that the build makes in
# its own directory, the soname (libdialog.so.<ABI>, 15.0.0) and the
# development name libdialog.so, are not installed, so the program could not
# load its library and nothing could link -ldialog. Make the same two links.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install-full || return 1
  local d="$STAGE$PREFIX/lib" f so
  f=$(cd "$d" && ls libdialog.so.* | head -n 1)
  so=$("$QNX_HOST/usr/bin/$QNX_TRIPLE-readelf" -d "$d/$f" | sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p')
  [ -n "$so" ] || return 1
  [ "$so" = "$f" ] || ln -sfn "$f" "$d/$so"
  ln -sfn "$so" "$d/libdialog.so"
}
