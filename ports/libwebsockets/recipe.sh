VERSION=5.1.0; GIT=https://github.com/warmcat/libwebsockets.git; REF=v5.1.0
# QNX patches: 0001 no d_type in struct dirent (disk cache scan), 0002 no SA_RESTART (stub child). Otherwise upstream now keeps SDP 8's standard TCP keepalive
# names (TCP_KEEPIDLE, ...) and defines ETHER_ADDR_LEN for QNX in
# libwebsockets.h -- the two changes 4.5.8 needed (kept in versions/4.5.8).
DEPS="openssl zlib"
CMAKE_ARGS_EXTRA=( -DLWS_WITH_SHARED=ON -DLWS_WITH_STATIC=ON
                   -DLWS_WITHOUT_TESTAPPS=ON -DLWS_WITHOUT_TEST_SERVER=ON
                   -DLWS_WITH_MINIMAL_EXAMPLES=OFF
                   # -Werror: SDP 8.0.6's headers define LITTLE_ENDIAN, which
                   # the unix platform header of 4.x defined again (5.x checks
                   # first); kept off so a new compiler warning does not stop
                   # the build
                   -DDISABLE_WERROR=ON
                   # 5.x turns HTTP/3 on by default and then forces GnuTLS
                   # (its QUIC path does not use OpenSSL): 5.1.0-r0 linked
                   # libgnutls although DEPS is openssl. Keep TLS on OpenSSL,
                   # as 4.5.8 had it, and leave HTTP/3 off.
                   -DLWS_WITH_HTTP3=OFF -DLWS_WITH_GNUTLS=OFF
                   -DLWS_OPENSSL_LIBRARIES="$STAGE$PREFIX/lib/libssl.so;$STAGE$PREFIX/lib/libcrypto.so"
                   -DLWS_OPENSSL_INCLUDE_DIRS="$STAGE$PREFIX/include" )
