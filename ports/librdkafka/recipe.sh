# librdkafka: <what it is, in one line>. Ported by request; see ports/librdkafka/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=2.16.0; GIT=https://github.com/confluentinc/librdkafka.git; REF=v2.16.0
# SASL (Cyrus) is not ported: the client is built without it (SASL PLAIN/SCRAM/OAUTHBEARER
# are librdkafka's own and stay). The examples and the test suite are not built.
DEPS="openssl zlib zstd lz4 curl"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DWITH_SASL=OFF -DRDKAFKA_BUILD_EXAMPLES=OFF -DRDKAFKA_BUILD_TESTS=OFF )
