# libdvdread: reads DVD-Video structures -- the UDF file system of a disc,
# an ISO image or a VIDEO_TS directory, the IFO tables (titles, chapters,
# audio and subtitle streams) and the VOB blocks. Under libdvdnav, mpv's
# dvd:// reader, GStreamer's dvdreadsrc and mkvmerge's DVD chapter import.
VERSION=7.1.2; GIT=https://code.videolan.org/videolan/libdvdread.git; REF=7.1.2
DEPS=""
BUILDSYS=meson
# libdvdcss=disabled: not linked (libdvdcss is not ported). As upstream
# builds it then, libdvdread looks for libdvdcss.so.2 with dlopen() at run
# time and reads unscrambled discs and images without it.
MESON_ARGS_EXTRA=( -Dlibdvdcss=disabled -Denable_docs=false )
# With a .git directory meson.build makes a ChangeLog out of "git log",
# which fails on the shallow build checkout; a release has no use for it.
do_patch() { rm -rf "$SRCROOT/.git"; }
