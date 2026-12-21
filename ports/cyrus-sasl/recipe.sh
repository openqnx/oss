# cyrus-sasl: Cyrus SASL, the Simple Authentication and Security Layer library
# (RFC 4422) that mail, LDAP and XMPP servers and clients use to authenticate:
# libsasl2, its mechanism plugins in lib/sasl2, the sasldb tools
# (saslpasswd2, sasldblistusers2, pluginviewer) and the saslauthd daemon.
VERSION=2.1.28
TARBALL=https://github.com/cyrusimap/cyrus-sasl/releases/download/cyrus-sasl-2.1.28/cyrus-sasl-2.1.28.tar.gz
SHA256=7ccfc6abd01ed67c1a0924b353e526f1b766b21f42d4562ee635a8ebfc5bb38c
DEPS="openssl gdbm libxcrypt"
BUILDSYS=autotools
# Mechanisms: PLAIN, LOGIN, ANONYMOUS, CRAM-MD5, DIGEST-MD5, SCRAM-SHA-1/256,
# OTP -- the hashes and ciphers from this workspace's OpenSSL (the staging
# tree comes before the SDP, whose OpenSSL is 3.0).
# Off: GSSAPI/GS2 (no Kerberos here), SRP and NTLM (upstream marks them
# experimental/unsupported), the SQL auxprop and LDAPDB (LDAPDB would need
# openldap, which itself builds against this library).
# sasldb (the user database of saslpasswd2 and the sasldb auxprop): gdbm.
# lmdb would also do, but on QNX an LMDB file is as large as its map from the
# start (ports/lmdb, patch 0001); gdbm grows with its contents.
# Plugins: libsasl2 loads every lib/sasl2/*.so with dlopen() (the .la files
# are not installed; it reads the .so names directly).
# crypt() (PLAIN against /etc/passwd-style hashes, saslauthd's shadow and
# getpwent mechanisms) is not in QNX's libc (only the SDP's static liblogin.a):
# libxcrypt's libcrypt (docs/porting-hazards.md 143).
# saslauthd: built, with its getpwent, shadow (getspnam in QNX's libc),
# rimap and httpform mechanisms; without PAM -- QNX's PAM headers come with
# the SDP, and linking its libpam would make the daemon depend on the SDP's
# configuration -- and without Kerberos. Its socket directory is under the
# prefix, which is writable on a target ($PREFIX/var/state/saslauthd).
# The sample client/server programs are not built (demo code).
# The configure check "underscore before symbols" links a program and runs
# the build machine's nm over it; QNX ELF symbols have no underscore: answered.
# andrew_cv_runpath_switch=none: configure adds -Wl,-rpath,<dir> for each
# library directory it is given, which would put build paths into binaries.
CONF_ENV=( sasl_cv_uscore=no andrew_cv_runpath_switch=none )
# include/makemd5 is a generator run on the build machine (it writes
# md5global.h): built with the build machine's compiler, but the Makefile also
# hands it the target CPPFLAGS (the QNX headers): built first without them.
do_build() {
  make -C "$B/include" CPPFLAGS= md5global.h && make -C "$B" -j"$(nproc)"
}
CONF_ARGS_EXTRA=( --enable-shared --disable-static
                  --with-openssl=yes
                  --enable-plain --enable-login --enable-anon --enable-cram
                  --enable-digest --enable-scram --enable-otp
                  --disable-gssapi --disable-srp --disable-ntlm --disable-passdss
                  --disable-krb4 --disable-sql --disable-ldapdb --without-ldap
                  --with-dblib=gdbm --with-dbpath="$PREFIX/etc/sasldb2"
                  --with-plugindir="$PREFIX/lib/sasl2" --with-configdir="$PREFIX/lib/sasl2:$PREFIX/etc/sasl2"
                  --with-saslauthd="$PREFIX/var/state/saslauthd" --without-pam
                  --with-devrandom=/dev/urandom
                  --disable-sample --disable-macos-framework )
