# arp-scan 1.10.0: finds the hosts on the local network by sending ARP
# requests to every address of a range and listing the replies (IP, MAC
# address and the vendor from the IEEE OUI list). Ported by request; see
# ports/arp-scan/README.md.
# On QNX it takes the BSD link layer (patches/0001): QNX 8's io-sock is
# FreeBSD's network stack, so the interface MAC address comes from sysctl
# NET_RT_IFLIST (struct sockaddr_dl) and the frames go out and come in
# through libpcap's BPF capture (/dev/bpf). Sending and capturing need root.
VERSION=1.10.0; GIT=https://github.com/royhills/arp-scan.git; REF=1.10.0
# The libpcap port (shared libpcap.so, BPF capture): its headers and library
# are found before the older libpcap.a and pcap.h in the SDP.
DEPS="libpcap"
BUILDSYS=autotools
# The git tree ships configure.ac only: qnxbuild runs autoreconf.
# POSIX regex (target ranges like 192.168.0.1-192.168.0.20) is in QNX's
# libregex, not libc; sysctl, getifaddrs and socket are in libsocket (on
# every link already).
CONF_ENV=( LIBS=-lregex )
# No libcap (POSIX.1e capabilities) on QNX: run it as root.
CONF_ARGS_EXTRA=( --without-libcap )
# make install ends with a hook that runs setcap or, when that fails, makes
# arp-scan set-user-ID root on the build machine's copy. The package installs
# a normal program instead (run it as root, as tcpdump), so take the mode
# back to 755 and drop a capability setcap may have set.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  chmod 755 "$STAGE$PREFIX/bin/arp-scan"
  if command -v setcap >/dev/null; then setcap -r "$STAGE$PREFIX/bin/arp-scan" 2>/dev/null || true; fi
}
