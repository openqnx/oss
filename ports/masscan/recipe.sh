# masscan 1.3.2: an asynchronous TCP/UDP port scanner with its own TCP/IP
# stack (raw frames out and in through libpcap), banner grabbing and many
# output formats (list, JSON, XML, grepable, binary). Ported by request; see
# ports/masscan/README.md.
# QNX 8's io-sock is FreeBSD's network stack: patches/0001 lets masscan's BSD
# code find the default interface and gateway (routing socket) on QNX too;
# frames go through libpcap's BPF capture (/dev/bpf), so scanning needs root.
# masscan loads libpcap at run time (dlopen), not at link time: patches/0003
# also tries its soname, libpcap.so.1, which the run-time package has.
VERSION=1.3.2; GIT=https://github.com/robertdavidgraham/masscan.git; REF=1.3.2
# The libpcap port: loaded at run time, so it is no build dependency (masscan
# has its own copy of the few pcap declarations it uses), but a scan does
# not work without it.
DEPS=""
RUNTIME_DEPS="libpcap"
BUILDSYS=custom
# The Makefile builds in the source tree (tmp/, bin/): build in a copy.
do_configure() { cp -a "$S/." "$B/"; }
# The Makefile picks its LIBS by "$(CC) -dumpmachine", which qcc does not
# answer (no Linux/BSD match): dlopen is in QNX's libc, sockets in libsocket,
# threads in libc. GITVER is the release, not "git describe" of the copy.
do_build() {
  make -C "$B" CC="qcc -V$QCC_TARGET" \
    CFLAGS="-g -O2 -Wall -I. -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS" \
    LIBS="-lm -lsocket" GITVER=1.3.2 -j"$(nproc)"
}
# The man page is the doc/masscan.8 that upstream's Debian packaging installs.
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man8"
  install -m755 "$B/bin/masscan" "$STAGE$PREFIX/bin/masscan"
  install -m644 "$B/doc/masscan.8" "$STAGE$PREFIX/share/man/man8/masscan.8"
}
