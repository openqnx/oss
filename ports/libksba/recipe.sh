VERSION=1.9.3
TARBALL=https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.3.tar.bz2
SHA256=56738cd7b2cf8f614dd3e6da5d54108b94c554d902054426ed479b92986c7217
BUILDSYS=autotools
DEPS="libgpg-error"
# configure probes PATH for gpgrt-config and would otherwise pick up the build
# host's copy, which reports the host's libgpg-error rather than ours.
CONF_ENV=( GPGRT_CONFIG="$STAGE$PREFIX/bin/gpgrt-config" )
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-doc
                  --with-libgpg-error-prefix="$STAGE$PREFIX" )
