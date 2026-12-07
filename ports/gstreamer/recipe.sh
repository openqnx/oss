VERSION=1.26.11; GIT=https://gitlab.freedesktop.org/gstreamer/gstreamer.git; REF=1.26.11
DEPS="glib libxml2"
SUBDIR=subprojects/gstreamer
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Dexamples=disabled -Dbenchmarks=disabled
  -Dtools=enabled -Dgst_debug=true
  -Dintrospection=disabled -Ddoc=disabled
  -Dptp-helper-permissions=none     # setuid helper install needs root
  -Dlibunwind=disabled -Dlibdw=disabled -Ddbghelp=disabled
  -Dbash-completion=disabled
)

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
