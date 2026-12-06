# java-cacerts: the Java trust store, /usr/local/etc/ssl/certs/java/cacerts --
# a JKS keystore (password "changeit", as the JDK's own) of the CA certificates
# the ca-certificates component installs, so Java's TLS (HTTPS, LDAPS) can
# verify servers. A JDK links its lib/security/cacerts here (openjdk25 does).
# Follows QNX's own package (qnx-ports/aports, extra/java-cacerts 1.1, the one
# oss.qnx.com ships) in what it makes and where; QNX's makes the keystore on the
# target with p11-kit's `trust extract --format=java-cacerts`, from a
# ca-certificates update hook. This tree's p11-kit is built without its trust
# module and tool, and its ca-certificates is the curl/Mozilla bundle without
# update hooks, so the keystore is written here at build time from that bundle
# (mkjks.py: the JDK's JKS format, aliases from the bundle's titles, its
# timestamp the bundle's "as of" date, so the same bundle gives the same file).
# A new ca-certificates means rebuilding this component. No upstream source.
VERSION=1.1
DEPS="ca-certificates"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp "$WS/ports/java-cacerts/mkjks.py" "$SRCROOT/"; }
do_build() {
  local pem="$STAGE_SYSROOT$PREFIX/ssl/cert.pem" when
  [ -f "$pem" ] || { echo "no $PREFIX/ssl/cert.pem in staging: build ca-certificates first"; return 1; }
  when=$(sed -n 's/^## Certificate data from Mozilla as of: //p' "$pem" | head -n1)
  when=$(date -u -d "$when" +%s) || return 1
  mkdir -p "$B" && python3 -I "$S/mkjks.py" "$pem" "$B/cacerts" "$when"
}
do_install() {
  install -d "$STAGE$PREFIX/etc/ssl/certs/java" && \
  install -m644 "$B/cacerts" "$STAGE$PREFIX/etc/ssl/certs/java/cacerts"
}
