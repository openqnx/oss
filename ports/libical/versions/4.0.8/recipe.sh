# libical: iCalendar (RFC 5545) library: parse, build and expand calendar events. Ported by request; see ports/libical/README.md.
# C and C++ libraries only: no Java, GLib, introspection or Vala bindings and no docs (host tools
# the cross build lacks). Built-in time zone data: QNX targets usually have no /usr/share/zoneinfo.
VERSION=4.0.8; GIT=https://github.com/libical/libical.git; REF=v4.0.8
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DLIBICAL_JAVA_BINDINGS=False -DLIBICAL_GLIB=False
                   -DLIBICAL_GOBJECT_INTROSPECTION=False -DLIBICAL_GLIB_VAPI=False -DLIBICAL_BUILD_DOCS=False
                   -DLIBICAL_ENABLE_BUILTIN_TZDATA=True )
