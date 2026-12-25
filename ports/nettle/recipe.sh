VERSION=4.0
TARBALL=https://ftp.gnu.org/gnu/nettle/nettle-4.0.tar.gz
SHA256=3addbc00da01846b232fb3bc453538ea5468da43033f21bb345cb1e9073f5094
BUILDSYS=autotools
DEPS="gmp"
# Nettle 4.0 dropped --with-lib-path/--with-include-path ("use CFLAGS and
# LDFLAGS instead"); gmp is found through the staging paths every Autotools
# component gets in CPPFLAGS and LDFLAGS.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-documentation )
