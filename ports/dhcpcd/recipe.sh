VERSION=10.5.3
TARBALL=https://github.com/NetworkConfiguration/dhcpcd/releases/download/v10.5.3/dhcpcd-10.5.3.tar.xz
SHA256=d6ed68a8ab4abe8759c5ec35545d2b3e4abbb9bf3c184d2c7a88eb4cac887fe1
BUILDSYS=custom
# dhcpcd's configure is hand-written (not autoconf) and builds in its source
# directory, so the tree is copied into the build directory first.
do_configure() { cp -a "$S/." "$B/" && cd "$B" && \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" \
  ./configure --host="$QNX_TRIPLE" --os=qnx --prefix="$PREFIX" \
     --sysconfdir="$PREFIX/etc" --libexecdir="$PREFIX/libexec" \
     --dbdir=/var/db/dhcpcd --runstatedir=/var/run \
     --disable-privsep --without-openssl --with-hooks=; }
do_build() { make -C "$B" -j"$(nproc)"; }
do_install() { make -C "$B" DESTDIR="$STAGE" install; }
