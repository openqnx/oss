# PDFio: a small C library for reading and writing PDF files (objects,
# streams, pages, content, encryption), by the author of CUPS. Here for
# libcupsfilters 2.2, which does its PDF work with it (>= 1.6.4).
VERSION=1.6.7
TARBALL=https://github.com/michaelrsweet/pdfio/releases/download/v1.6.7/pdfio-1.6.7.tar.gz
SHA256=4ca478ed8399ec0176b7cb849fd9c368305f357a985d44301d669170496e432a
DEPS="zlib libpng"
BUILDSYS=custom
# PDFio's configure writes one Makefile for a build in the source tree (no
# VPATH), so configure and build in a copy of it, with the compiler settings
# the autotools driver uses. Shared library only (libpdfio.so.1); PNG images
# through libpng.
do_configure() {
  cp -a "$S/." "$B/" && cd "$B" && \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
  CFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" --enable-shared --disable-static --enable-libpng
}
# The library only: "all" also links the test programs.
do_build() { make -C "$B" -j"$(nproc)" libpdfio.so.1; }
# The install target depends on "all" (the test programs) and installs the
# example sources and the HTML manual: copy what a library package needs.
do_install() {
  local d="$STAGE$PREFIX"
  mkdir -p "$d/lib/pkgconfig" "$d/include" "$d/share/man/man3" && \
  install -m 755 "$B/libpdfio.so.1" "$d/lib/" && ln -sf libpdfio.so.1 "$d/lib/libpdfio.so" && \
  install -m 644 "$B/pdfio.h" "$B/pdfio-content.h" "$d/include/" && \
  install -m 644 "$B/pdfio.pc" "$d/lib/pkgconfig/" && \
  install -m 644 "$B/doc/pdfio.3" "$d/share/man/man3/"
}
