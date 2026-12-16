VERSION=4.2.2
TARBALL=https://ftp.gnu.org/gnu/mpfr/mpfr-4.2.2.tar.xz
SHA256=b67ba0383ef7e8a8563734e2e889ef5ec3c3b898a01d00fa0a6869ad81c6ce01
DEPS="gmp"
BUILDSYS=autotools
# Thread safety: configure cannot run its TLS test when cross-building and left
# it off, so threads shared the flags, exponent range and constant caches (4
# threads computing pi gave wrong values, then SIGSEGV). -Bsymbolic: the QNX
# loader leaves a __thread initialiser that is the address of another symbol
# (R_AARCH64_ABS64) at 0 in the main thread; binding locally avoids it.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --with-gmp="$STAGE$PREFIX" --enable-thread-safe )
LDFLAGS_APPEND="-Wl,-Bsymbolic"
