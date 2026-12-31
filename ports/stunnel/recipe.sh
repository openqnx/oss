# stunnel: TLS for programs that have none. It takes connections on one side
# in the clear and on the other in TLS ("client = yes" for the way out, a
# certificate for the way in), with certificate checking, SNI, PSK and OCSP.
VERSION=5.83
TARBALL=https://www.stunnel.org/downloads/stunnel-5.83.tar.gz
SHA256=986a39247ba6531a2c5c460cd2f74beb15160e8f3ce452c37ba3622444701ff2
DEPS="openssl"
BUILDSYS=autotools
# The TLS library is found in the staging tree; SSLDIR is only used for -I and
# -L. It is not compiled in: the certificates a service trusts are named in
# its configuration (CAfile, CApath).
# No mimalloc: stunnel takes that allocator whenever it finds one.
CONF_ENV=( ac_cv_header_mimalloc_h=no ac_cv_search_mi_malloc=no )
CONF_ARGS_EXTRA=( --with-ssl="$STAGE$PREFIX" --with-threads=pthread
  --sysconfdir=/usr/local/etc --localstatedir=/usr/local/var
  --disable-libwrap --disable-systemd --disable-static
  # The OpenSSL of these ports has no FIPS provider.
  --disable-fips )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # Start files of init systems QNX does not have, and a packaging file.
  rm -f "$STAGE$PREFIX"/share/doc/stunnel/examples/stunnel.{init,service,rh.init,spec}
  install -Dm644 "$S/tools/stunnel.bash" "$STAGE$PREFIX/share/bash-completion/completions/stunnel"
  install -Dm644 "$S/COPYING.md" "$STAGE$PREFIX/share/licenses/stunnel/COPYING.md"
  install -Dm644 "$S/COPYRIGHT.md" "$STAGE$PREFIX/share/licenses/stunnel/COPYRIGHT.md"
}
