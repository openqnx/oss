# ngtcp2: QUIC protocol library in C (RFC 9000/9001/9002), with its TLS glue
# library libngtcp2_crypto_ossl for OpenSSL 3.5's own QUIC TLS API; together
# with nghttp3 the base of HTTP/3 in curl. Libraries only.
VERSION=1.27.0; GIT=https://github.com/ngtcp2/ngtcp2.git; REF=v1.27.0
DEPS="openssl"
# Crypto backend: this workspace's OpenSSL (3.5), which has the QUIC TLS
# callbacks (SSL_set_quic_tls_cbs) ngtcp2's "ossl" backend uses: it builds
# libngtcp2_crypto_ossl. The staging tree comes before the SDP, whose OpenSSL
# 3.0 has no QUIC API (configure would stop there). GnuTLS, wolfSSL,
# BoringSSL and picotls backends are off: one TLS stack, the one curl uses.
# ENABLE_LIB_ONLY: no examples (they need libev and nghttp3 and are demo
# servers/clients) and no unit tests; the on-target test is
# tests/src/test_ngtcp2.c. Shared libraries only, as nghttp2.
CMAKE_ARGS_EXTRA=( -DENABLE_LIB_ONLY=ON -DENABLE_SHARED_LIB=ON -DENABLE_STATIC_LIB=OFF
                   -DBUILD_TESTING=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   -DENABLE_OPENSSL=ON -DOPENSSL_ROOT_DIR="$STAGE$PREFIX"
                   -DENABLE_GNUTLS=OFF -DENABLE_WOLFSSL=OFF -DENABLE_BORINGSSL=OFF
                   -DENABLE_PICOTLS=OFF -DENABLE_JEMALLOC=OFF )
