# OpenSSH client and server. Version as in the QNX Everywhere 8.0.4r1 image.
# (The QNX SDP ships its own OpenSSH; this one installs under /usr/local.)
VERSION=10.7p2
TARBALL=https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p2.tar.gz
SHA256=16f91007ae0b9730bafaa2d5f2ecf085e03e815d2c4283c325b4bfbb20d12460
# Also linked at run time (found by scripts/gen-dependency-index): libxcrypt
DEPS="openssl zlib libxcrypt"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --sysconfdir=/usr/local/etc/ssh --with-privsep-path=/var/empty --with-pid-dir=/var/run
                  --without-pam --without-selinux --disable-strip --with-ssl-dir="$STAGE$PREFIX" --with-zlib="$STAGE$PREFIX" )
# The QNX patches change configure.ac; regenerate configure from it.
do_patch() { cd "$SRCROOT" && autoreconf -fi; }
