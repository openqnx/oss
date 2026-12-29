VERSION=1.28.10
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-plugins-ugly
DEPS="gst-plugins-base x264 libcdio libdvdread"
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Ddoc=disabled -Dnls=enabled
  -Dgpl=enabled                 # x264 is GPL; the plugin set refuses to build it otherwise
  -Dx264=enabled
  # cdiocddasrc reads audio CD images through libcdio (libcdio has no QNX
  # drive driver); dvdreadsrc reads DVD titles through libdvdread
  -Dcdio=enabled -Ddvdread=enabled
  # not ported: the legacy-codec corner of this plugin set
  -Da52dec=disabled -Dmpeg2dec=disabled -Dsidplay=disabled
)

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
