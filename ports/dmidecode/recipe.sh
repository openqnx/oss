# dmidecode: prints what the firmware's SMBIOS/DMI table says about the
# machine: board, BIOS, processor, memory modules and their slots.
# Only for x86_64: there the table is found by scanning the BIOS area
# (0xF0000-0xFFFFF). On aarch64 its address comes only from the UEFI system
# table, which QNX does not hand to programs. For the same reason an x86
# machine booted through UEFI may report that no entry point was found.
VERSION=3.7
TARBALL=https://download.savannah.gnu.org/releases/dmidecode/dmidecode-3.7.tar.xz
SHA256=2c3aed12c85a1e6a9410d406d5e417c455466dc1bc7c89278bb32cf7cad91e8a
BUILDSYS=custom
ARCHES_SUPPORTED="x86_64"
# biosdecode, vpddecode and ownership are left out: they look for tables of
# old PC BIOSes and of a few vendors' machines.
do_build() {
  rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && \
  make CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" MACHINE=none \
    LDFLAGS="-Wl,--no-as-needed -lsocket" CFLAGS="-D_QNX_SOURCE -O2 -Wall $QNX_PREFIX_MAP_FLAGS -D_FILE_OFFSET_BITS=64" dmidecode
}
do_install() {
  install -Dm755 "$B/dmidecode" "$STAGE$PREFIX/sbin/dmidecode" && \
  install -Dm644 "$B/man/dmidecode.8" "$STAGE$PREFIX/share/man/man8/dmidecode.8"
}
