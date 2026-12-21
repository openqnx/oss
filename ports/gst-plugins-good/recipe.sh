VERSION=1.28.10
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-plugins-good
# taglib: ID3v2/APEv2 tag writing (id3v2mux, apev2mux); mpg123: MP3 decoding
# (mpg123audiodec); libcaca: colour text-mode video output (cacasink);
# speex: the Speex speech codec (speexenc, speexdec); wavpack: WavPack
# lossless audio (wavpackenc, wavpackdec).
DEPS="gst-plugins-base flac libpng libjpeg-turbo libvpx lame zlib cairo libsoup gdk-pixbuf bzip2 gtk3 taglib mpg123 libcaca speex wavpack"
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Dexamples=disabled -Ddoc=disabled -Dnls=enabled
  # ported and enabled
  -Dflac=enabled -Dpng=enabled -Djpeg=enabled -Dvpx=enabled -Dlame=enabled
  -Dy4m=enabled                       # moved here from gst-plugins-bad in 1.28
  -Dcairo=enabled -Dsoup=enabled -Dgdk-pixbuf=enabled -Dbz2=enabled -Dgtk3=enabled
  -Dtaglib=enabled -Dmpg123=enabled -Dlibcaca=enabled -Dspeex=enabled -Dwavpack=enabled
  # Linux-kernel or desktop-only subsystems QNX does not have
  -Dv4l2=disabled -Doss=disabled -Doss4=disabled -Dpulse=disabled
  -Djack=disabled -Dximagesrc=disabled -Dqt5=disabled -Dqt6=disabled
  -Dwaveform=disabled -Ddirectsound=disabled -Dosxaudio=disabled -Dosxvideo=disabled
  -Ddv1394=disabled                   # FireWire (libraw1394/libiec61883)
  # their libraries are not ported (yet): twolame, libshout, libdv, aalib
  -Dtwolame=disabled -Dshout2=disabled
  -Ddv=disabled -Daalib=disabled
  # adaptivedemux2 (DASH/HLS/MSS) is off
  -Dadaptivedemux2=disabled
)

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
