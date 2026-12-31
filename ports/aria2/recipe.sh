# aria2: a download program for HTTP(S), FTP, SFTP, BitTorrent and Metalink
# that fetches one file from several places at once; it can run as a daemon
# controlled over JSON-RPC (off unless asked for).
VERSION=1.37.0
TARBALL=https://github.com/aria2/aria2/releases/download/release-1.37.0/aria2-1.37.0.tar.xz
SHA256=60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b
DEPS="gnutls nettle gmp c-ares libssh2 libxml2 sqlite zlib"
RUNTIME_DEPS="ca-certificates"
BUILDSYS=autotools
# GnuTLS, not OpenSSL: aria2's licence allows linking with OpenSSL only under
# OpenSSL's licence of before version 3.
# epoll is an emulation on QNX without edge triggering; aria2 has poll() too.
CONF_ARGS_EXTRA=( --disable-nls --without-openssl --with-gnutls --with-libnettle --with-libgmp --without-libgcrypt
                  --without-libexpat --with-libxml2 --with-libssh2 --with-libcares --with-sqlite3 --with-libz
                  --disable-epoll --with-ca-bundle="$PREFIX/ssl/cert.pem"
                  --with-bashcompletiondir="$PREFIX/share/bash-completion/completions" )
# -pipe: the compiler driver qcc hands it on to the compiler, which refuses it.
do_patch() { sed -i 's/\(EXTRAC[X]*FLAGS\) -pipe"/\1"/' "$SRCROOT/configure"; ! grep -q -e '-pipe"' "$SRCROOT/configure"; }
