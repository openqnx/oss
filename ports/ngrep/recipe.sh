# ngrep: grep for network traffic: prints the packets whose payload matches a
# regular expression, live from an interface or from a capture file (-I), with
# a BPF filter as in tcpdump. Live capture needs root.
VERSION=1.49.0
TARBALL=https://github.com/jpr5/ngrep/archive/refs/tags/v1.49.0.tar.gz
SHA256=6c94b31681316b7469a3ace92d2aeec7c9f490bd6782453dff2ade0e289a3348
DEPS="libpcap pcre2"
BUILDSYS=custom
# pcre2: this tree's, not the GNU regex copy of 1993 in the source.
# dropprivs: ngrep would change to the user "nobody", which a QNX image need
# not have, and stop without it. container-resolution: names of Docker
# containers, not on QNX.
do_build() {
  mkdir -p "$B" && cp -a "$S/." "$B/" || return 1   # its Makefile builds in the source tree only
  ( cd "$B" && CC="qcc -V$QCC_TARGET" CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
    CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
    LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" LIBS="-lsocket" \
    NGREP_PCRE2_CONFIG_SCRIPT="$STAGE$PREFIX/bin/pcre2-config" \
    ./configure --host="$QNX_TRIPLE" --target="$QNX_TRIPLE" --prefix="$PREFIX" \
      --enable-ipv6 --enable-pcre2 --disable-dropprivs --disable-container-resolution \
      --with-pcap-includes="$STAGE$PREFIX/include" ) || return 1
  make -C "$B" debug
}
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man8" &&
  install -m 755 "$B/ngrep" "$STAGE$PREFIX/bin/ngrep" &&
  install -m 644 "$B/ngrep.8" "$STAGE$PREFIX/share/man/man8/ngrep.8"
}
