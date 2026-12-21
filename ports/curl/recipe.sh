VERSION=8.24.0; GIT=https://github.com/curl/curl.git; REF=curl-8_24_0
DEPS="openssl zlib nghttp2 c-ares brotli zstd nghttp3 ngtcp2"
# HTTP/3: ngtcp2 for QUIC, nghttp3 for HTTP/3 framing and QPACK.
# The OpenSSL here is 3.5 (ports/openssl), whose own QUIC TLS API
# (SSL_set_quic_tls_cbs) ngtcp2 drives through libngtcp2_crypto_ossl -- the
# path curl's CMake takes for OpenSSL >= 3.5 (it then requires ngtcp2 >= 1.12).
# The SDP's OpenSSL 3.0 has no QUIC API; OPENSSL_ROOT_DIR below keeps it out.
# The HTTP/3 proxy (USE_PROXY_HTTP3) is upstream-experimental and stays off.
# LDAP stays off as before: CMake enables it on its own as soon as openldap is
# in staging, which would add an undeclared libldap/liblber
# run-time dependency without anyone asking for ldap:// in curl.
# wcurl (a shell script curl installs) calls tr and fold, which a QNX target does not have,
# so coreutils is a run-time dependency.
RUNTIME_DEPS="coreutils"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_CURL_EXE=ON -DBUILD_TESTING=OFF
                   -DCURL_USE_OPENSSL=ON -DOPENSSL_ROOT_DIR="$STAGE$PREFIX"
                   -DUSE_NGHTTP2=ON -DUSE_NGTCP2=ON -DENABLE_ARES=ON
                   -DCURL_BROTLI=ON -DCURL_ZSTD=ON
                   -DCURL_USE_LIBPSL=OFF -DCURL_USE_LIBSSH2=OFF
                   -DCURL_DISABLE_LDAP=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   -DHAVE_SENDMMSG=0 )
# HAVE_SENDMMSG=0: lib/vquic reads QUIC datagrams with recvmmsg() whenever
# sendmmsg() exists; on QNX that path lost the server's reply (a
# Version Negotiation answer never reached ngtcp2, the attempt ran into the
# connect time-out on every target). Without it curl uses recvmsg(), its
# generic path; sending already uses sendmsg(). (chrony's QNX port avoids
# recvmmsg() the same way.)
