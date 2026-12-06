# libetpan: mail protocol library (IMAP, SMTP, POP3, NNTP, MIME and mailbox formats). Ported by request; see ports/libetpan/README.md.
# Built from the git tag: autogen.sh makes configure (the default autotools step runs it).
VERSION=2.0.1; GIT=https://github.com/dinhvh/libetpan.git; REF=2.0.1
# TLS (STARTTLS, IMAPS, SMTPS) through OpenSSL; charset conversion through
# GNU libiconv; zlib for IMAP COMPRESS.
DEPS="openssl zlib libiconv"
BUILDSYS=autotools
# Without its git submodules: they are OpenSSL, Cyrus SASL and other libraries
# bundled for the upstream iOS/Android builds, unused here (and a large clone).
do_fetch() { git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || { rm -rf "$SRCROOT"; return 1; }; }
# Optional features left out so the library depends only on what DEPS names:
# ICU (iconv covers charset conversion), JMAP/JSON and RSS feeds (json-c,
# libxml2, curl), SASL and GnuTLS (OpenSSL already provides TLS), and the
# Berkeley DB / LMDB message caches.
CONF_ARGS_EXTRA=( --disable-static --with-openssl --with-zlib --without-icu --without-json --without-jmap
                  --without-feed --without-curl --without-sasl --without-gnutls --without-rnp
                  --disable-db --disable-lmdb )
