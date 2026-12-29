# libcdio-paranoia: CD audio extraction (cdparanoia's jitter and error
# correction) on top of libcdio -- libcdio_cdda, libcdio_paranoia and the
# cd-paranoia program. mpv's cdda:// reader needs it.
# Upstream numbers releases "10.2+2.0.2": cdparanoia III 10.2, which the
# code derives from, plus libcdio-paranoia's own version. VERSION carries
# the second part (package versions cannot hold a "+").
# On QNX it reads CD images (BIN/CUE, NRG) through libcdio's image drivers;
# there is no CD-ROM device driver for QNX in libcdio.
VERSION=2.0.2
TARBALL=https://github.com/libcdio/libcdio-paranoia/releases/download/release-10.2%2B2.0.2/libcdio-paranoia-10.2%2B2.0.2.tar.bz2
SHA256=186892539dedd661276014d71318c8c8f97ecb1250a86625256abd4defbf0d0c
DEPS="libcdio"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-example-progs )
# The man page rule would run the freshly built tools through help2man,
# which a cross build cannot do: the tarball's pages are installed.
# (configure looks help2man up with AC_PATH_PROG, which keeps a preset
# value only through its cache variable.)
CONF_ENV=( HELP2MAN=/bin/true ac_cv_path_HELP2MAN=/bin/true )
