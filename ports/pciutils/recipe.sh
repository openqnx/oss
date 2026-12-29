# pciutils: lspci lists the PCI devices with their names, registers and
# capabilities ("lspci", "lspci -nn", "lspci -vv", "lspci -t"). It reads the
# configuration space through the QNX PCI server, so it needs root.
VERSION=3.15.0
TARBALL=https://mirrors.edge.kernel.org/pub/software/utils/pciutils/pciutils-3.15.0.tar.xz
SHA256=c02940f430841ecf158d5d9a50007afc4d5353c8678a2455003ca0b2c4e9f5ff
BUILDSYS=custom
# The names of vendors and devices are read from hwdata's pci.ids.
RUNTIME_DEPS="hwdata"
# Only lspci is installed. setpci and pcilmr write to the devices, and
# update-pciids would replace the file that belongs to hwdata. The PCI Library
# stays inside lspci: the system has a different library of the same name.
do_build() {
  rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && \
  make HOST="$QNX_CPU-qnx" CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" \
    AR="$QNX_HOST/usr/bin/$QNX_TRIPLE-ar" RANLIB="$QNX_HOST/usr/bin/$QNX_TRIPLE-ranlib" \
    CFLAGS="-D_QNX_SOURCE -O2 -Wall -Wno-parentheses $QNX_PREFIX_MAP_FLAGS" \
    PREFIX="$PREFIX" IDSDIR="$PREFIX/share/hwdata" SHARED=no ZLIB=no DNS=no \
    lspci lspci.8 pci.ids.5
}
do_install() {
  install -Dm755 "$B/lspci" "$STAGE$PREFIX/bin/lspci" && \
  install -Dm644 "$B/lspci.8" "$STAGE$PREFIX/share/man/man8/lspci.8" && \
  install -Dm644 "$B/pci.ids.5" "$STAGE$PREFIX/share/man/man5/pci.ids.5"
}
