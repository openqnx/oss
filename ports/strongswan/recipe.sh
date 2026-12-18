VERSION=6.2.0; GIT=https://github.com/strongswan/strongswan.git; REF=6.2.0
DEPS="openssl"
BUILDSYS=autotools
# Built from the git tag, configure turns on extended warnings with -Werror
# (only for builds from the repository, not from release tarballs), and GCC 12
# false positives stop the build: -Wmaybe-uninitialized in utils/backtrace.c,
# and in 6.2.0's unit tests -Warray-bounds (memset_noop with a zero length in
# test_bio_reader.c) and -Wuse-after-free (test_chunk.c reads freed memory on
# purpose to check that chunk_clear wiped it). --disable-warnings builds it as
# the release tarball does.
CFLAGS_APPEND="-Wno-error=maybe-uninitialized"
# --disable-defaults also drops three defaults that matter:
#  * pki, the certificate tool (keys, CSRs, self-signed and issued certs);
#  * constraints, which enforces X.509 name/path-length/policy constraints --
#    without it charon trusts a chain that violates its CA's name constraints,
#    and libstrongswan_tests' certnames suite fails 0/10;
#  * revocation (CRL/OCSP checking of peer certificates).
CONF_ARGS_EXTRA=( --disable-kernel-netlink --enable-kernel-pfkey --enable-kernel-pfroute --disable-gmp --enable-openssl
                  --disable-scripts --disable-stroke --enable-swanctl --disable-defaults --enable-charon
                  --enable-ikev2 --enable-nonce --enable-random --enable-pem --enable-pkcs1 --enable-pkcs8 --enable-x509
                  --enable-pubkey --enable-sha2 --enable-hmac --enable-socket-default --enable-vici --enable-updown
                  --enable-kdf --with-capabilities=no
                  --enable-pki --enable-constraints --enable-revocation --disable-warnings )
