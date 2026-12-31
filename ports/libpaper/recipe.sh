# libpaper: paper sizes by name and the system/user default paper (paper(1),
# paperspecs), as used by ghostscript, cups-filters and other print tools.
VERSION=2.3.1
TARBALL=https://github.com/rrthomas/libpaper/releases/download/v2.3.1/libpaper-2.3.1.tar.gz
SHA256=4620df57f6c9f1c95f80da63c556cb01ffbb57a77ee123f744cf97cd65f5aa84
BUILDSYS=autotools
# sysconfdir is $PREFIX/etc (the package tree's own, see hazard 124): the
# system-wide paperspecs and default paper size live there.
CONF_ARGS_EXTRA=( --disable-static --sysconfdir=/usr/local/etc )
