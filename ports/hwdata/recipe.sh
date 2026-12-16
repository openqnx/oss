# hwdata: the hardware identification databases -- pci.ids, usb.ids,
# pnp.ids, the IEEE OUI/IAB registries -- in share/hwdata, as read by
# lspci/lsusb-style tools and libraries (and hwdata.pc to find them).
# Data, the same for every architecture.
VERSION=0.414
TARBALL=https://github.com/vcrhonek/hwdata/archive/refs/tags/v0.414.tar.gz
SHA256=553944a95d4ffedab13745a16a9fa552394f05b273b4a8318b11b0d456b23159
BUILDSYS=custom
# Its own configure (not autoconf) writes Makefile.inc. The kernel-module
# blacklist (lib/modprobe.d) is a Linux modprobe file: left out.
do_build() { rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && ./configure --prefix="$PREFIX" --disable-blacklist; }
do_install() { make -C "$B" DESTDIR="$STAGE" install; }
