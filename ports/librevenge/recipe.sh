# librevenge: base library of the document import filters (libwpd, libwpg, ...) used by LibreOffice. Ported by request; see ports/librevenge/README.md.
# No unit tests (they need cppunit) and no API documentation (doxygen).
VERSION=0.0.5
TARBALL=https://downloads.sourceforge.net/project/libwpd/librevenge/librevenge-0.0.5/librevenge-0.0.5.tar.xz
SHA256=106d0c44bb6408b1348b9e0465666fa83b816177665a22cd017e886c1aaeeb34
DEPS="boost zlib"            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static --disable-tests --without-docs --disable-werror )
