# libxpm: the X PixMap (XPM) image format library (libXpm) -- colour icons and
# pixmaps of X clients; libXaw's pixmap converter and xterm's icon need it.
VERSION=3.5.20
# Release tarball, signed by the X.Org maintainer (libXpm-3.5.20.tar.xz.sig,
# key 3AB2 8523 2C46 AE43 D8E1 92F4 DAB0 F78E A6E7 E2D2, Good signature 2026-12-21).
TARBALL=https://xorg.freedesktop.org/releases/individual/lib/libXpm-3.5.20.tar.xz
SHA256=c064ead03e4dde78afdeb121fe0b644d25c550444cf903fbdc537f1a78f3ef74
DEPS="libx11 libxext libxt xorgproto"
BUILDSYS=autotools
# --disable-open-zfile: reading foo.xpm.gz/.Z runs gzip/uncompress through a
# pipe, at a path configure takes from the *build* machine (/usr/bin/gzip),
# which a QNX target need not have there. Plain .xpm files and in-memory
# data are unaffected (that is all X clients use).
# --disable-unit-tests: they need GLib's test framework and run on the build host.
# The programs cxpm and sxpm (convert/show an XPM) are built as usual.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-open-zfile --disable-unit-tests )
# configure finds libintl (gettext) in staging and would link sxpm/cxpm to it
# for translated messages -- a run-time dependency nobody declared. Messages in
# English, no libintl: the library itself never used it.
CONF_ENV=( ac_cv_search_gettext=no )
