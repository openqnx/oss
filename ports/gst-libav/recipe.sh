VERSION=1.26.11
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-libav
DEPS="gst-plugins-base ffmpeg"
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Ddoc=disabled -Dtests=disabled )

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
