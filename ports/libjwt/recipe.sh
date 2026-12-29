# libjwt: JSON Web Tokens in C (RFC 7519): build and sign tokens, verify and
# check their claims, with JWK/JWKS key sets (RFC 7517) and JWE. Algorithms
# HS256/384/512, RS256/384/512, PS256/384/512, ES256/384/512, ES256K, EdDSA.
# Tools: jwt-generate, jwt-verify, jwk2key, key2jwk, jwe-encrypt, jwe-decrypt.
VERSION=3.8.0; GIT=https://github.com/benmcollins/libjwt.git; REF=v3.8.0
# jansson: the JSON of headers, claims and keys. openssl: every signature and
# key operation (the one crypto backend built here).
DEPS="jansson openssl"
# WITH_GNUTLS is "auto detect" upstream: off, so that the library does not
# pick up a second crypto backend when gnutls happens to be staged.
# WITH_LIBCURL (fetching a JWKS from a URL inside the library) stays at
# upstream's default, off: an application loads the key set from a file or a
# buffer it fetched itself.
# WITH_TESTS: upstream's test suite needs the "check" library and is run on
# the build machine.
# Doxygen: when the build machine has it, upstream generates and installs man3
# pages and HTML; not looked for, so that every build installs the same files.
CMAKE_ARGS_EXTRA=( -DWITH_OPENSSL=ON -DWITH_GNUTLS=OFF -DWITH_MBEDTLS=OFF
                   -DWITH_LIBCURL=OFF -DWITH_TESTS=OFF
                   -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON )
# patches/0001: the *.i files that upstream makes by running the compiler's
# preprocessor by hand get qcc's -V<target> too.
