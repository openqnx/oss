# openldap: OpenLDAP, the LDAP client libraries (libldap, liblber), the ldap*
# command line tools (ldapsearch, ldapadd, ldapmodify, ldapwhoami, ...) and
# the slapd directory server with its LMDB backend and slap* tools.
VERSION=2.7.2
TARBALL=https://www.openldap.org/software/download/OpenLDAP/openldap-release/openldap-2.7.2.tgz
SHA256=aad731aa22118ff327b9b4ddfc4b6f18ef9476586205da88a532e90940b523d2
DEPS="openssl cyrus-sasl libxcrypt"
BUILDSYS=autotools
# TLS (ldaps://, StartTLS) with this workspace's OpenSSL; SASL binds (and
# slapd's {SASL} password check, --enable-spasswd) with cyrus-sasl.
# slapd: the mdb backend (LMDB, built into slapd from OpenLDAP's own copy of
# liblmdb), the relay backend and the syncprov overlay (upstream's defaults),
# {CRYPT} passwords through crypt() from libxcrypt (QNX's libc has none:
# docs/porting-hazards.md 143). No loadable modules: the
# backends and overlays are linked into slapd. Not built: lloadd (the load
# balancer, needs libevent and is a separate daemon), the WiredTiger backend,
# systemd notification, TCP wrappers. (2.7 retired the SQL and Perl backends.)
# Patches 0001-0003: the QNX changes of ports/lmdb, on OpenLDAP's copy of
# LMDB (QNX's mmap() does not map past the end of a file, write() does not
# show in an existing mapping, stale process-shared mutexes in lock.mdb).
# With 0001 an mdb database occupies its "maxsize" on disk from the start
# (slapd's default: 10 MiB).
# OpenLDAP 2.7 carries LMDB 1.0, whose file format differs from the 0.9 of
# OpenLDAP 2.6: a database directory written by a 2.6 slapd is not opened.
# Move the data as LDIF: slapcat with the old version, slapadd with this one.
# Cross build answers: select() in one thread lets the others run (QNX
# threads are preemptive; configure cannot run its test program here);
# memcmp works.
CONF_ENV=( ac_cv_func_memcmp_working=yes ol_cv_c_posix_regex=yes
           CC="qcc -V$QCC_TARGET -D_QNX_SOURCE -I$BUILD_DIR/$QNX_ARCH/$NAME/include -I$SRC_DIR/$NAME/include" )
# CC carries OpenLDAP's own include directories (the generated headers of the
# build tree, then the source's) ahead of everything else: the staging -I in
# CFLAGS comes before the ones the Makefiles add, so on an update the
# installed <ldap.h>, <lber.h> and <ldap_features.h> of the version before
# were used (2.7's libldap did not compile with 2.6's ldap.h:
# "LDAP_X_SERVER_UNKNOWN undeclared").
# slapd's LMDB backend is built from OpenLDAP's own copy of LMDB
# (libraries/liblmdb, 1.0.3 in 2.7.2) and checks at start that the library
# it runs matches the lmdb.h it was compiled with. back-mdb.h includes
# "lmdb.h", and the staging -I in CFLAGS came before the bundled directory, so
# with ports/lmdb (another version) in staging slapd was compiled against the other
# header and every start ended with "MDB library version mismatch".
# -iquote is searched for "..." includes before any -I.
CFLAGS_APPEND="-iquote $SRC_DIR/openldap/libraries/liblmdb"
CONF_ARGS_EXTRA=( --enable-shared --disable-static
                  --with-tls=openssl --with-cyrus-sasl --enable-spasswd
                  --with-yielding-select=yes --with-threads=posix
                  --without-systemd --without-fetch --disable-wrappers
                  --enable-slapd --enable-mdb=yes --enable-relay=yes --enable-syncprov=yes
                  --enable-crypt --disable-modules --disable-balancer
                  --disable-wt --disable-argon2 )
# The manual pages are put together with soelim (groff), which the build
# machine need not have: the same thing -- a ".so <file>" line replaced by
# that file, relative to the page's directory -- done with awk.
do_build() {
  cat > "$B/soelim.sh" <<'SH'
#!/bin/sh
exec awk '/^\.so[ \t]/ { f = $2; n = 0; while ((getline l < f) > 0) { print l; n++ } close(f); if (n) next } { print }' "$@"
SH
  chmod +x "$B/soelim.sh"
  make -C "$B" -j"$(nproc)" SOELIM="$B/soelim.sh"
}
# STRIP_OPTS: upstream installs programs with "install -s", which runs the
# build machine's strip on QNX binaries. The slap* tools are links to slapd
# that upstream makes with the staging path in them: made relative again.
do_install() {
  make -C "$B" DESTDIR="$STAGE" STRIP_OPTS= SOELIM="$B/soelim.sh" install || return 1
  local t
  for t in slapadd slapcat slapdn slapindex slapmodify slappasswd slaptest slapauth slapacl slapschema; do
    ln -sfn ../libexec/slapd "$STAGE$PREFIX/sbin/$t" || return 1
  done
}
