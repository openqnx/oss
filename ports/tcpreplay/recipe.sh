# tcpreplay: sends the packets of a capture file (pcap) to an interface at the
# recorded or another speed. tcpprep splits a capture into client and server
# side, tcprewrite edits addresses, ports and layer 2, tcpreplay-edit does both
# in one step, tcpbridge joins two interfaces, tcpcapinfo prints a
# capture's headers (tcpliveplay is for Linux only).
# Sending goes through /dev/bpf and needs root; the file tools do not.
VERSION=4.6.4
TARBALL=https://github.com/appneta/tcpreplay/releases/download/v4.6.4/tcpreplay-4.6.4.tar.gz
SHA256=2cee57d7177fa50f56dd414fb666d9135353d6d9dd59711378966d8e125d4008
# "tcpreplay -v" prints the packets with tcpdump.
DEPS="libpcap"
RUNTIME_DEPS="tcpdump"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --with-libpcap="$STAGE$PREFIX" --enable-dynamic-link
  --with-tcpdump="$PREFIX/bin/tcpdump" --enable-local-libopts --disable-static )
CONF_ENV=(
  # Libraries that configure adds for libpcap on Linux; ours needs none.
  ac_cv_lib_dbus_1_dbus_malloc=no ac_cv_lib_nl_nl_cache_alloc=no
  # The option parser would link libintl for messages it has no translations of.
  ac_cv_lib_intl_gettext=no ac_cv_header_libintl_h=no
  # A run test. Both architectures read unaligned words.
  unaligned_cv_fail=no
  # POSIX regular expressions are in libregex.
  LIBS=-lregex )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/tcpreplay/LICENSE"
}
