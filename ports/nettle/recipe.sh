VERSION=3.10.2
TARBALL=https://ftp.gnu.org/gnu/nettle/nettle-3.10.2.tar.gz
SHA256=fe9ff51cb1f2abb5e65a6b8c10a92da0ab5ab6eaf26e7fc2b675c45f1fb519b5
BUILDSYS=autotools
DEPS="gmp"
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-documentation
                  --with-lib-path="$STAGE$PREFIX/lib" --with-include-path="$STAGE$PREFIX/include" )
