VERSION=1.9.2
TARBALL=https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.2.tar.bz2
SHA256=c7e7cf0fa8c556bcd80758bf2dc842bc023fd07461ea684789029db4252c1122
BUILDSYS=autotools
DEPS="libgpg-error"
# configure probes PATH for gpgrt-config and would otherwise pick up the build
# host's copy, which reports the host's libgpg-error rather than ours.
CONF_ENV=( GPGRT_CONFIG="$STAGE$PREFIX/bin/gpgrt-config" )
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-doc
                  --with-libgpg-error-prefix="$STAGE$PREFIX" )
