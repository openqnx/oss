# screen: GNU Screen, the terminal multiplexer (detachable sessions, several windows on one terminal).
# Tarball checked against its GNU signature (key 7832918905C6D316DFB54313898D726C87C5AFE3, Alexander Naumov).
VERSION=5.0.4
TARBALL=https://ftp.gnu.org/gnu/screen/screen-5.0.4.tar.gz
SHA256=8abd465f20e7f5e0eb506557bfdb8f9dea411667a34403aad20b6391c718aa21
# ncurses: the terminal database screen reads through tgetent().
# libxcrypt: QNX's <unistd.h> declares crypt() but libc does not implement it; the
# screen lock (C-a x) checks the password with it.
DEPS="ncurses libxcrypt"
BUILDSYS=autotools
# --disable-pam: QNX has no libpam for applications. The lock falls back to getspnam().
# utmp stays off (the default): QNX 8 has no utmpx, so windows are not registered as logins.
# The socket directory stays the default $HOME/.screen (mode 0700, created on first use,
# $SCREENDIR overrides it): writable by every user, no system directory or setuid needed.
CONF_ARGS_EXTRA=( --disable-pam )
# configure takes the first library with tgetent(): the SDP's own libtermcap would win.
# Use the ncursesw built here. crypt() comes from libxcrypt (see DEPS).
CONF_ENV=( ac_cv_search_tgetent=-lncursesw ac_cv_search_crypt=-lcrypt )
# "screen -v" prints the build date: pin it to the release (2026-12-21) so rebuilds are identical.
do_build() { make -C "$B" -j"$(nproc)" SOURCE_DATE_EPOCH=1797885737; }
# The upstream install chowns the binary to root and makes it setuid 4755 when the build
# runs as root (as it does in the build container). Without utmp and with the socket in
# $HOME screen needs no privileges, so the package installs an ordinary 0755 binary.
do_install() {
  make -C "$B" DESTDIR="$STAGE" SOURCE_DATE_EPOCH=1797885737 install || return 1
  chmod 0755 "$STAGE$PREFIX/bin/screen-$VERSION"
}
