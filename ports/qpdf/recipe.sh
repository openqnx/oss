# qpdf: structural, content-preserving PDF transformation -- the library
# (libqpdf, C++ and C API) and the qpdf, fix-qdf and zlib-flate programs:
# linearise, encrypt/decrypt, split/merge pages, inspect PDF structure.
# qpdf 12 removed the PointerHolder and replaceOrRemoveKey() API that
# cups-filters 1.28 used; cups-filters 2 (libcupsfilters 2.2) no longer uses
# qpdf at all. qpdf 12 needs C++20.
VERSION=12.4.4
TARBALL=https://github.com/qpdf/qpdf/releases/download/v12.4.4/qpdf-12.4.4.tar.gz
SHA256=a01a144904e591f075ffb9e9e559efb52996279badd88ac46d662d3bbc5e36ef
BUILDSYS=cmake
DEPS="zlib libjpeg-turbo openssl"
# Crypto (RC4/AES/SHA for PDF encryption) from OpenSSL; the native
# implementation stays built in as well. No static library, no manual, no
# example sources.
CMAKE_ARGS_EXTRA=( -DBUILD_STATIC_LIBS=OFF -DBUILD_DOC=OFF -DUSE_IMPLICIT_CRYPTO=OFF -DREQUIRE_CRYPTO_NATIVE=ON -DREQUIRE_CRYPTO_OPENSSL=ON
                   -DDEFAULT_CRYPTO=openssl -DINSTALL_EXAMPLES=OFF -DINSTALL_MANUAL=OFF )
