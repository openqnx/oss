# libdvdnav: DVD-Video navigation on libdvdread -- the virtual machine that
# runs a disc's menus and program chains (titles, chapters, angles, button
# highlights), as players use it: mpv's dvdnav:// reader, GStreamer's
# resindvd.
VERSION=7.0.0; GIT=https://code.videolan.org/videolan/libdvdnav.git; REF=7.0.0
DEPS="libdvdread"
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Denable_docs=false -Denable_examples=false )
