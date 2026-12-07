VERSION=1.26.11
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-plugins-ugly
DEPS="gst-plugins-base x264"
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Ddoc=disabled -Dnls=enabled
  -Dgpl=enabled                 # x264 is GPL; the plugin set refuses to build it otherwise
  -Dx264=enabled
  # not ported: the DVD/legacy-codec corner of this plugin set
  -Da52dec=disabled -Dcdio=disabled
  -Ddvdread=disabled -Dmpeg2dec=disabled -Dsidplay=disabled
)

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
