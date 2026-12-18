VERSION=1.28.10
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-plugins-good
DEPS="gst-plugins-base flac libpng libjpeg-turbo libvpx lame zlib cairo libsoup gdk-pixbuf bzip2 gtk3"
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Dexamples=disabled -Ddoc=disabled -Dnls=enabled
  # ported and enabled
  -Dflac=enabled -Dpng=enabled -Djpeg=enabled -Dvpx=enabled -Dlame=enabled
  -Dy4m=enabled                       # moved here from gst-plugins-bad in 1.28
  # Linux-kernel or desktop-only subsystems QNX does not have
  -Dv4l2=disabled -Doss=disabled -Doss4=disabled -Dpulse=disabled
  -Djack=disabled -Dximagesrc=disabled -Dgtk3=enabled -Dqt5=disabled -Dqt6=disabled
  -Dwaveform=disabled -Ddirectsound=disabled -Dosxaudio=disabled -Dosxvideo=disabled
  # not ported (yet)
  -Dcairo=enabled -Dsoup=enabled -Dwavpack=disabled
  -Dspeex=disabled -Dtaglib=disabled -Dtwolame=disabled
  -Dmpg123=disabled -Dshout2=disabled -Ddv=disabled -Ddv1394=disabled
  -Daalib=disabled -Dlibcaca=disabled -Dgdk-pixbuf=enabled -Dbz2=enabled
  -Dadaptivedemux2=disabled
)

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
