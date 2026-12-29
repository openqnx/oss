# krb5: MIT Kerberos 5 -- the Kerberos and GSS-API libraries (libkrb5,
# libgssapi_krb5, libk5crypto, libkadm5clnt/srv, libkdb5, libgssrpc), the
# client tools (kinit, klist, kdestroy, kpasswd, kvno, ktutil, kswitch, ksu,
# kadmin) and the servers (krb5kdc, kadmind, kpropd with kdb5_util,
# kadmin.local, kprop), with the PKINIT, SPAKE, OTP and encrypted-timestamp
# preauthentication plugins.
VERSION=1.22.5
TARBALL=https://kerberos.org/dist/krb5/1.22/krb5-1.22.5.tar.gz
SHA256=b46a99a5e56ea8f027e9315dd0a149f37b72257d56c61d415d6293d43674f43d
# The tarball holds doc/ and src/; configure is in src/.
SUBDIR=src
# openssl: PKINIT (certificates), the TLS module (HTTPS KDC proxy) and SPAKE
# group arithmetic; the Kerberos ciphers themselves are krb5's own ("builtin"
# crypto, upstream's default).
# e2fsprogs: libcom_err and libss. krb5 carries its own copies of both, with
# the same header names, the same compile_et and mk_cmds programs and the
# same development links as the ones e2fsprogs installs, so only one
# component can provide them: the system copies are used, as Linux
# distributions do (--with-system-et --with-system-ss).
DEPS="openssl e2fsprogs"
BUILDSYS=autotools
# patches/0001: config/shlib.conf has no entry for QNX, so only static
# libraries would be built (and none of the dlopen'ed plugins).
#
# --disable-rpath: no run path in programs and libraries (it would name the
# install prefix and be searched before LD_LIBRARY_PATH on QNX).
# --without-keyutils: the Linux kernel keyring ccache type. --without-lmdb:
# the KDC database is the default DB2 module (krb5's own Berkeley DB 1.85).
# --without-ldap: no LDAP KDC database backend. --without-libedit: kadmin
# and ktutil read their commands without line editing.
# --disable-aesni: the AES-NI assembler source is only assembled (with yasm)
# for Linux-style targets; said explicitly so that a build machine with yasm
# gives the same result.
# --disable-nls: no message catalogues (QNX has the "C" locale only).
# The built-in libverto (the event loop of krb5kdc and kadmind, with its own
# libev) is used: there is no libverto component.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-rpath --disable-nls
                  --with-system-et --with-system-ss
                  --with-crypto-impl=builtin --with-tls-impl=openssl
                  --without-keyutils --without-lmdb --without-ldap --without-libedit
                  --disable-aesni
                  --localstatedir="$PREFIX/var" --runstatedir=/var/run )
# Answers for the checks configure can only make by running a program:
# constructor and destructor attributes work with QNX's GCC and loader;
# printf() takes positional arguments (the answer is reported only); the
# system libss works.
# compile_et is e2fsprogs' shell script: configure would test the one on
# PATH, but the one used is the staged copy (see _krb5_make), which produces
# the et_<name>_error_table symbols krb5 needs and has no --textdomain.
# getgroups() fills a gid_t array; the replay cache directory is /tmp (QNX
# has no /var/tmp).
CONF_ENV=( krb5_cv_attr_constructor_destructor=yes,yes ac_cv_printf_positional=yes
           krb5_cv_system_ss_okay=yes
           ac_cv_prog_compile_et=compile_et krb5_cv_compile_et_useful=yes
           krb5_cv_compile_et_textdomain=no
           ac_cv_type_getgroups=gid_t krb5_cv_sys_rcdir=/tmp )
# regcomp()/regexec() (auth_to_local rules, principal name globbing in
# kadmin, PKINIT certificate matching) are in QNX's libregex, not libc.
LDFLAGS_APPEND="-lregex"
# The makefiles run "compile_et" and "mk_cmds" from PATH for the system
# com_err and ss. Both are shell scripts (awk and sed) in e2fsprogs: run the
# staged copies with their template directories, which the scripts otherwise
# look for under the install prefix on the build machine.
_krb5_make() {
  make -C "$B" \
    "COMPILE_ET-sys=env _ET_DIR_OVERRIDE=$STAGE_SYSROOT$PREFIX/share/et sh $STAGE_SYSROOT$PREFIX/bin/compile_et" \
    "MAKE_COMMANDS-sys=env _SS_DIR_OVERRIDE=$STAGE_SYSROOT$PREFIX/share/ss sh $STAGE_SYSROOT$PREFIX/bin/mk_cmds" \
    "$@"
}
do_build() { _krb5_make -j"$(nproc)"; }
# ksu is installed set-user-ID root by upstream ("install -m 4755 -o root",
# which only root can do, and the makefile ignores the failure and installs
# nothing). The package carries it as an ordinary program: to use ksu, make
# it set-user-ID root on the target (chown root; chmod u+s).
do_install() {
  _krb5_make DESTDIR="$STAGE" 'INSTALL_SETUID=$(INSTALL) -m 755' install || return 1
  # The KDC database directory starts empty, and packages leave out empty directories.
  local d
  for d in var/krb5kdc; do
    install -d "$STAGE$PREFIX/$d" && : > "$STAGE$PREFIX/$d/.keep" || return 1; done
}
