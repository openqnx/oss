# mbedtls 4.x: TLS and X.509 (libmbedtls, libmbedx509) on top of
# TF-PSA-Crypto 1.x (libtfpsacrypto, the PSA Crypto API), which the release
# tarball carries in tf-psa-crypto/ and builds in the same tree. The legacy
# crypto API of 3.x is gone: applications use psa/crypto.h.
VERSION=4.3.0
TARBALL=https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-4.3.0/mbedtls-4.3.0.tar.bz2
SHA256=1c87cba094cb40f097ebe0eba440a74939b71dab4e1d0d566bc90749ff381d18
CMAKE_ARGS_EXTRA=( -DUSE_SHARED_MBEDTLS_LIBRARY=ON -DUSE_STATIC_MBEDTLS_LIBRARY=ON
                   -DENABLE_TESTING=OFF -DENABLE_PROGRAMS=OFF
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # Upstream installs libmbedcrypto.so.<version> and libmbedcrypto.a, the
  # historical names, as byte copies of libtfpsacrypto -- the shared one
  # keeps the soname libtfpsacrypto.so.2. A program that reaches the library
  # by both names (dlopen of libmbedcrypto.so.18 next to a DT_NEEDED
  # libtfpsacrypto.so.2) could map two copies, each with its own PSA key
  # store and RNG state: make the old names links to the one library.
  local l="$STAGE$PREFIX/lib" t
  t=$(cd "$l" && ls libtfpsacrypto.so.*.*.* | head -n 1)
  [ -n "$t" ] && [ -f "$l/libmbedcrypto.so.$VERSION" ] && ln -sf "$t" "$l/libmbedcrypto.so.$VERSION"
  [ -f "$l/libmbedcrypto.a" ] && ln -sf libtfpsacrypto.a "$l/libmbedcrypto.a"
  return 0
}
