# openvpn: the OpenVPN 2 daemon -- an SSL/TLS virtual private network over
# UDP or TCP, as a client or a server, with routed (tun) and bridged (tap)
# tunnels.
# QNX 8's network stack (io-sock) is FreeBSD's, with FreeBSD's tun(4) and
# tap(4) devices, ifconfig and route: patches/0001 makes QNX a target that
# is built with OpenVPN's FreeBSD code (tunnel device, addresses, routes,
# default gateway through the routing socket). Opening the tunnel device and
# configuring addresses and routes need root.
VERSION=2.7.10
TARBALL=https://github.com/OpenVPN/openvpn/releases/download/v2.7.10/openvpn-2.7.10.tar.gz
SHA256=0584613ade97a5ab67bf3e7b99feaaf6a70d50f8a2600a66cc32ed2458d64d63
# openssl: TLS and the data channel ciphers. lzo, lz4: the --compress /
# --comp-lzo algorithms (kept for peers that still send compressed packets).
DEPS="openssl lzo lz4"
BUILDSYS=autotools
# --disable-dco: data channel offload is a kernel module (ovpn on Linux,
# if_ovpn on FreeBSD) that io-sock does not have; the data channel runs in
# the daemon. --disable-plugin-auth-pam: QNX's PAM comes with the SDP and
# its configuration (as in cyrus-sasl, not linked). The down-root plugin is
# built. --disable-unit-tests: they need cmocka and run on the build machine.
# No PKCS#11 (pkcs11-helper is not ported), no systemd, no SELinux.
CONF_ARGS_EXTRA=( --with-crypto-library=openssl --enable-lzo --enable-lz4
                  --disable-dco --disable-plugin-auth-pam --enable-plugin-down-root
                  --disable-unit-tests --disable-systemd --disable-selinux --disable-pkcs11 )
# IFCONFIG, ROUTE: configure looks for the programs on the build machine and
# compiles the paths it finds into openvpn; on QNX both are in /sbin.
# rst2man/rst2html: not looked for, so that the manual pages the release
# tarball ships are installed whatever the build machine has.
# git: not looked for either. With it, a source tree that happens to lie
# inside some git checkout gets that checkout's branch and commit in
# "openvpn --version"; this is the release tarball.
CONF_ENV=( IFCONFIG=/sbin/ifconfig ROUTE=/sbin/route
           ac_cv_prog_RST2MAN= ac_cv_prog_RST2HTML= ac_cv_prog_GIT= )
# patches/0001 changes configure.ac together with the generated configure
# and config.h.in: give the generated files the newer time stamp, so that
# make does not run autoconf and automake again.
do_patch() {
  sleep 1
  touch "$SRCROOT"/aclocal.m4
  sleep 1
  touch "$SRCROOT"/configure "$SRCROOT"/config.h.in
  find "$SRCROOT" -name Makefile.in -exec touch {} +
}
