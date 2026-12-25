# libcupsfilters: the filter functions of cups-filters 2 as a library --
# pdftopdf (page handling), pdftoraster, texttopdf, imagetopdf/imagetoraster,
# rastertopdf/pwgtopdf, PCLm, bannertopdf, PPD-less driverless printing
# support (IPP attributes to printer capabilities), colour management and
# the raster helpers; with its banner/test page templates and charsets.
# Split out of cups-filters with 2.0; cups-filters 2 and libppd build on it.
# 2.2 is plain C: PDFio in place of QPDF, and Poppler's pdftoppm program in
# place of libpoppler (pdftoraster).
VERSION=2.2.1
TARBALL=https://github.com/OpenPrinting/libcupsfilters/releases/download/2.2.1/libcupsfilters-2.2.1.tar.xz
SHA256=0a22b849d5068c4c86b20fbb4192d3faa3dabcc9ee844c8fd73710ed821d4860
BUILDSYS=autotools
DEPS="cups pdfio fontconfig freetype lcms2 libjpeg-turbo libpng libtiff zlib libexif"
RUNTIME_DEPS="cups poppler"
# files that cups-filters 1.x carried itself: take them over when it is still installed
REPLACES="cups-filters<2"
# Off, as in the cups-filters 1.28 port: Ghostscript and mutool (the
# Poppler-based path takes their place), D-Bus colour management, NLS.
# Off too: JPEG XL input (new in 2.2; would add libjxl).
# pdftoppm, ippfind: the target's paths (configure only records the names
# when cross compiling).
CONF_ARGS_EXTRA=( --disable-static --enable-shared --disable-ghostscript --disable-mutool
                  --disable-dbus --disable-nls --without-jpegxl
                  --with-pdftoppm-path="$PREFIX/bin/pdftoppm"
                  --with-ippfind-path="$PREFIX/bin/ippfind"
                  --with-test-font-path=/dev/null )
# cupsd starts filters with a clean environment and passes no LD_* variable
# on (see ports/cups): DT_RPATH $PREFIX/lib, so the library finds libcups,
# libpdfio & co. when a filter loads it.
LDFLAGS_APPEND="-Wl,-rpath,$PREFIX/lib -Wl,--disable-new-dtags"
