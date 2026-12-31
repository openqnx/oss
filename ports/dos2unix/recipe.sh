# dos2unix, unix2dos, mac2unix, unix2mac: convert the line breaks of text files
# (and UTF-16 to UTF-8, unless told otherwise).
VERSION=7.5.8
TARBALL=https://downloads.sourceforge.net/project/dos2unix/dos2unix/7.5.8/dos2unix-7.5.8.tar.gz
SHA256=2f45beb650f3e84c3b8ae7f284d250c270166d0e1bba5a023e1cc64e1f6c4232
BUILDSYS=custom
do_configure() { cp -a "$S/." "$B/"; }
# D2U_OS: otherwise the build machine's uname. ENABLE_NLS is tested with ifdef,
# so empty means no translated messages. The programs only: the default target
# also regenerates the manual in all languages with Perl's pod tools and po4a.
_make_d2u() {
  make -C "$B" D2U_OS=qnx ENABLE_NLS= prefix="$PREFIX" CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" \
    CFLAGS="-O2 $QNX_PREFIX_MAP_FLAGS" "$@"
}
do_build() { _make_d2u dos2unix mac2unix unix2dos unix2mac; }
do_install() {
  _make_d2u DESTDIR="$STAGE" install-bin
  local d="$STAGE$PREFIX/share/man/man1" n
  install -d "$d"; install -m644 "$B/man/man1/dos2unix.1" "$d/"
  for n in mac2unix unix2dos unix2mac; do ln -sf dos2unix.1 "$d/$n.1"; done
}
