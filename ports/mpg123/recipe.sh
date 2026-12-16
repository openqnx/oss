VERSION=1.34.1
TARBALL=https://www.mpg123.de/download/mpg123-1.34.1.tar.bz2
SHA256=e96ff1978a60511fa2e23c06bcd056d81f57e2a11de7d3dcbbaca71975fcb0ad
BUILDSYS=autotools
# The decoder (libmpg123) and resampler (libsyn123) libraries only. QNX audio
# goes through io-snd/libasound and mpg123 has no output module for it, so
# libout123 and the player are left out: applications decode with libmpg123 and
# play through their own audio path. --disable-components turns everything off;
# each --enable-lib* then turns one library back on.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --with-cpu=generic_fpu
                  --disable-components --enable-libmpg123 --enable-libsyn123 )
