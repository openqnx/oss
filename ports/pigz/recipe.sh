# pigz: gzip that compresses on all processors at once; its output is an
# ordinary .gz file. -11 uses the Zopfli code that comes with it.
VERSION=2.8; GIT=https://github.com/madler/pigz.git; REF=v2.8
DEPS="zlib"
BUILDSYS=custom
do_configure() { cp -a "$S/." "$B/"; }
do_build() {
  make -C "$B" -j"$(nproc)" CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" \
    CFLAGS="-O3 -Wall -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
    LDFLAGS="-L$STAGE$PREFIX/lib" LIBS="-lm -lz" pigz
}
# The Makefile has no install target. unpigz is pigz under another name.
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m755 "$B/pigz" "$STAGE$PREFIX/bin/pigz"
  ln -sf pigz "$STAGE$PREFIX/bin/unpigz"
  install -m644 "$B/pigz.1" "$STAGE$PREFIX/share/man/man1/pigz.1"
  ln -sf pigz.1 "$STAGE$PREFIX/share/man/man1/unpigz.1"
}
