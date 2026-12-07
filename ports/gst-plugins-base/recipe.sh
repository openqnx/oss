VERSION=1.26.11
SRCROOT="$SRC_DIR/gstreamer"          # same monorepo as the core
SUBDIR=subprojects/gst-plugins-base
DEPS="gstreamer orc libogg libvorbis opus libtheora zlib"
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Dexamples=disabled -Dtools=enabled
  -Dintrospection=disabled -Ddoc=disabled -Dnls=enabled
  # what we have ported
  -Dogg=enabled -Dvorbis=enabled -Dopus=enabled -Dtheora=enabled
  # ALSA on the SDP's libasound (ALSA-compatible API, no alsa.pc): gstreamer
  # patches/0001 finds it; alsasink then plays through io-snd
  -Dalsa=enabled
  # desktop/Linux-only or not ported yet
  -Dcdparanoia=disabled -Dlibvisual=disabled
  -Dpango=disabled -Dtremor=disabled
  -Dx11=disabled -Dxvideo=disabled -Dxshm=disabled
  -Dgl=disabled -Dgl-graphene=disabled
)

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
