# GNU libcdio: reads CD-ROM and CD image file systems and structures --
# libcdio (devices and BIN/CUE, NRG and cdrdao TOC images), libiso9660
# (ISO 9660 with Joliet and Rock Ridge), libudf (UDF), their C++ wrappers,
# and the tools iso-info, iso-read, cd-info, cd-read, cd-drive and mmc-tool.
# On QNX it works on image files: libcdio has no QNX CD-ROM device driver
# (configure: "Don't have OS CD-reading support ... Will use generic
# support"), so cd-drive finds no drives.
VERSION=2.4.0
TARBALL=https://github.com/libcdio/libcdio-C/releases/download/2.4.0/libcdio-2.4.0.tar.bz2
SHA256=8e6a305f81e45a78b41ce696d34497cc208d97075469d7304c11a6d44bf006ac
# libiconv: Joliet file names (UCS-2BE) and CD-Text to UTF-8. With GNU
# libiconv staged its <iconv.h> is the one found, so it is the one linked.
DEPS="libiconv"
BUILDSYS=autotools
# Off: CDDB lookups in cd-info (libcddb is not ported), Video CD info
# (vcdimager), cdda-player (plays through a drive's analog output; needs a
# device driver and curses), the example programs.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --enable-cxx --enable-joliet --enable-rock
                  --disable-cddb --disable-vcd-info --without-cdda-player
                  --disable-example-progs --disable-cpp-progs )
# The man page rule runs each freshly built tool through help2man, which a
# cross build cannot do: the pages that come in the tarball are installed.
# (configure looks help2man up with AC_PATH_PROG, which keeps a preset
# value only through its cache variable.)
CONF_ENV=( HELP2MAN=/bin/true ac_cv_path_HELP2MAN=/bin/true )
