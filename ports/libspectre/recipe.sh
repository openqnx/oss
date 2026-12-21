# libspectre: a small library for rendering PostScript documents through
# Ghostscript's libgs -- page count, sizes, orientation, document metadata
# (DSC comments) and pages rendered to RGB at any scale. Evince's PostScript
# backend (ports/evince) uses it.
VERSION=0.2.12
TARBALL=https://libspectre.freedesktop.org/releases/libspectre-0.2.12.tar.gz
SHA256=55a7517cd3572bd2565df0cf450944a04d5273b279ebb369a895391957f0f960
DEPS="ghostscript"
BUILDSYS=autotools
# configure's libgs version check runs a program: in a cross build it
# assumes the version is good (ports/ghostscript is 10.x, it needs >= 9.53).
# No test programs, no API documentation (doxygen).
CONF_ARGS_EXTRA=( --disable-static --enable-shared --disable-test )
# The library's headers include <libspectre/spectre-macros.h>, found only
# through the source tree's top directory, which the build adds only when
# it builds inside the source tree: the build directory here is separate.
CFLAGS_APPEND="-I$SRC_DIR/libspectre"
