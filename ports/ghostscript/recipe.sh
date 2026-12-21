# GPL Ghostscript: the PostScript and PDF interpreter -- gs (renders and
# converts PostScript, EPS and PDF: to PDF/PDF-A/PS through pdfwrite and
# ps2write, to PNG/JPEG/TIFF/PNM/BMP/PCX rasters, to printer languages), the
# ps2pdf/pdf2ps/eps2eps/ps2ps/... scripts, and libgs with its C API
# (ghostscript/iapi.h) -- which libspectre (evince's PostScript backend)
# links -- plus the printer drivers (PCL, ESC/P, IJS, CUPS raster/PWG/URF)
# cups-filters' gstoraster/gstopxl and foomatic use. The PostScript init files
# and the URW base 35 Type 1 fonts are compiled into the library
# (COMPILE_INITS): gs runs with no data files installed.
VERSION=10.08.1
TARBALL=https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10081/ghostscript-10.08.1.tar.xz
SHA256=d0fd005b1c4bdefdc7f4810c944854475579cd0d64dfdb4aca45203d8744eca8
DEPS="freetype libpng libjpeg-turbo libtiff openjpeg zlib brotli fontconfig cups libpaper"
BUILDSYS=autotools

# The release archive carries its own copies of freetype, libjpeg, libpng,
# libtiff, OpenJPEG, Leptonica and Tesseract. Remove them so that configure
# takes the components above (one copy of each library on the system, fixed
# in one place), as Debian and Fedora do. Kept: lcms2mt (Artifex's
# thread-safe fork of lcms2, no other user), jbig2dec, extract, ijs and the
# gdevcups driver sources; zlib and brotli stay in the tree because the
# build-machine tools (genarch, mkromfs, ...) are built from them when cross
# compiling, while --without-local-zlib/--without-local-brotli make the
# target library use the system ones.
do_patch() {
  rm -rf "$SRCROOT"/freetype "$SRCROOT"/jpeg "$SRCROOT"/libpng "$SRCROOT"/tiff \
         "$SRCROOT"/openjpeg "$SRCROOT"/leptonica "$SRCROOT"/tesseract
}

# Ghostscript builds only inside its source tree, so the build directory gets
# a copy. configure cross-builds by itself: with --host differing from the
# build machine it configures a second time for the auxiliary programs that
# run during the build (CCAUX: the build machine's gcc) and derives arch.h
# from configure tests instead of running genarch on the target.
# - CPP is not set (unlike the default autotools step): an exported CPP would
#   reach the auxiliary configure and make it probe QNX's headers for the
#   build machine's compiler;
# - "-iquote ./base": Ghostscript's own headers first for #include "...":
#   the staging tree has a libmd-style sha2.h (SHA2_CTX) and md5.h, and its
#   include directory comes before -I./base on the compile line (CFLAGS and
#   the pkg-config flags of the libraries), so pdf/pdf_sec.c got the wrong
#   "sha2.h" (no SHA256_CTX) and did not compile. The staging headers come in
#   with -isystem for the same reason;
# - PKGCONFIG: configure ignores pkg-config when cross compiling unless told
#   which one to use (ours answers for the staging tree); CUPSCONFIG likewise
#   (the staged cups-config names the target paths);
# - memory alignment 8: the cross default is 4, wrong for 64-bit targets;
# - no X11, GTK (the gsx viewer) or D-Bus; no libidn (only the old libidn 1
#   is supported: no SASLprep of PDF passwords); no OCR devices (Tesseract
#   built in: --without-tesseract); --without-pdftoraster: cups-filters
#   installs CUPS's pdftoraster filter, Ghostscript's would clash with it;
# - every output device (--with-drivers=ALL, the default).
do_configure() {
  cp -a "$S"/. "$B"/ && cd "$B" || return 1
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
  CPPFLAGS="-D_QNX_SOURCE -isystem $STAGE$PREFIX/include" \
  CFLAGS="-O2 -D_QNX_SOURCE -iquote ./base -isystem $STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS $CFLAGS_APPEND" \
  LDFLAGS="-Wl,--push-state,--no-as-needed,-lc,--pop-state -L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lsocket -lm $LDFLAGS_APPEND" \
  CCAUX=gcc PKGCONFIG="$PKG_CONFIG" CUPSCONFIG="$STAGE$PREFIX/bin/cups-config" \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" \
    --without-local-zlib --without-local-brotli --with-system-libtiff \
    --enable-fontconfig --enable-cups --enable-openjpeg --disable-dbus --disable-gtk --without-x \
    --without-libidn --with-libpaper --without-tesseract --without-pdftoraster \
    --with-memory-alignment=8 --with-drivers=ALL
}
# libgs.so and gsc (gs linked against it), not the static gs: libspectre and
# other programs share the one library.
do_build() { cd "$B" && make -j"$(nproc)" so; }
# soinstall: libgs, its headers, gsc/gsx, the ps2pdf-style scripts, man
# pages and documentation. gsc becomes gs (what the scripts and every caller
# run), as in the distributions; gsx is the GTK viewer variant and is
# not built without GTK.
do_install() {
  cd "$B" && make DESTDIR="$STAGE" soinstall || return 1
  mv "$STAGE$PREFIX/bin/gsc" "$STAGE$PREFIX/bin/gs" || return 1
  rm -f "$STAGE$PREFIX/bin/gsx"
}
