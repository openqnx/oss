# netcat-openbsd 1.239: OpenBSD's nc (TCP/UDP/Unix-socket client and
# server, port scan with -z, SOCKS/HTTP proxy client), as Debian ships it.
# Ported by request; see ports/netcat-openbsd/README.md.
# The source is Debian's netcat-openbsd 1.239-1: OpenBSD's nc.c split out by
# Debian (orig tarball) plus Debian's patch series (debian/patches/series),
# which ports it off OpenBSD (no pledge/unveil, libbsd for the BSD functions)
# and adds the options Linux users expect (-q, -C, -b, -Z DCCP, port lists).
# patches/0001 replaces libbsd, which is not ported, with QNX's libc and
# libsocket and a small header for the four missing functions.
# Built without TLS (-c/-e/-R ...): Debian builds it that way too (its
# build-without-TLS-support.patch); OpenBSD's nc needs LibreSSL's libtls.
VERSION=1.239
TARBALL=https://deb.debian.org/debian/pool/main/n/netcat-openbsd/netcat-openbsd_1.239.orig.tar.gz
SHA256=8a2e52ea411f68c89952c944c32e4e5efbe901a566fb5fc6bbe92844a49b2a8e
# Debian's packaging and patches of 1.239-1, pinned like the source.
DEBIAN_TARBALL=https://deb.debian.org/debian/pool/main/n/netcat-openbsd/netcat-openbsd_1.239-1.debian.tar.xz
DEBIAN_SHA256=c0cd4380d674ef7e4dc96c2b970735b09a5e02741f50be96e6f5a2efc42e3119
DEPS=""
BUILDSYS=custom
# The orig tarball, then Debian's patch series in its order; qnxbuild applies
# patches/ after this.
do_fetch() {
  local tb="$WS/dist/$(basename "$TARBALL")" db="$WS/dist/$(basename "$DEBIAN_TARBALL")"
  mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$TARBALL" || return 1
  [ -f "$db" ] || curl -fsSL --retry 3 -o "$db" "$DEBIAN_TARBALL" || return 1
  echo "$SHA256  $tb" | sha256sum -c --status || { echo "checksum mismatch: $tb"; rm -f "$tb"; return 1; }
  echo "$DEBIAN_SHA256  $db" | sha256sum -c --status || { echo "checksum mismatch: $db"; rm -f "$db"; return 1; }
  tar xf "$tb" -C "$SRCROOT" --strip-components=1 && tar xJf "$db" -C "$SRCROOT" || return 1
  local p
  for p in $(sed 's/#.*//' "$SRCROOT/debian/patches/series"); do
    echo "-- debian patch $p"; patch -p1 -d "$SRCROOT" < "$SRCROOT/debian/patches/$p" || return 1
  done
}
# The Makefile sets CFLAGS itself and takes libbsd from pkg-config: give it
# our flags and QNX's libsocket (accept4, b64_ntop, getaddrinfo) instead.
# The prefix map keeps build paths out of the debug info. DEBIAN_VERSION
# puts Debian's patch level into the usage text (-h), as on Debian.
do_configure() { cp -a "$S/." "$B/"; }
do_build() {
  make -C "$B" CC="qcc -V$QCC_TARGET" \
    CFLAGS="-O2 -g -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS -DDEBIAN_VERSION=\\\"1.239-1\\\"" LIBS="-lsocket"
}
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m755 "$B/nc" "$STAGE$PREFIX/bin/nc"
  install -m644 "$B/nc.1" "$STAGE$PREFIX/share/man/man1/nc.1"
}
