# nghttp3: HTTP/3 library in C (HTTP/3 framing and QPACK header compression,
# RFC 9114/9204) on top of any QUIC stack; the HTTP/3 half of curl's and
# nghttp2's HTTP/3 support, next to ngtcp2 (QUIC). Library only.
VERSION=1.20.0; GIT=https://github.com/ngtcp2/nghttp3.git; REF=v1.20.0
DEPS=""
# The library alone (ENABLE_LIB_ONLY): the examples and the unit tests need a
# host-runnable test runner; the on-target test is tests/src/test_nghttp3.c.
# Shared library only, as the other HTTP libraries here (nghttp2).
CMAKE_ARGS_EXTRA=( -DENABLE_LIB_ONLY=ON -DENABLE_SHARED_LIB=ON -DENABLE_STATIC_LIB=OFF
                   -DBUILD_TESTING=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
