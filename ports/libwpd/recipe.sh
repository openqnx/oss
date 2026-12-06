# libwpd: library for reading WordPerfect documents (builds on librevenge). Ported by request; see ports/libwpd/README.md.
# No API documentation (doxygen); the converters wpd2html/wpd2raw/wpd2text are built.
VERSION=0.10.3
TARBALL=https://downloads.sourceforge.net/project/libwpd/libwpd/libwpd-0.10.3/libwpd-0.10.3.tar.xz
SHA256=2465b0b662fdc5d4e3bebcdc9a79027713fb629ca2bff04a3c9251fdec42dd09
DEPS="librevenge"            # components it needs first (ports/<name>), space separated
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-static --without-docs --disable-werror )
