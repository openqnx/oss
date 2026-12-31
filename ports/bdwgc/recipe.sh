# bdwgc: the Boehm-Demers-Weiser garbage collector, a malloc() for C and C++
# whose memory is freed by itself once nothing points to it (GC_MALLOC). w3m
# uses it. For programs with one thread: patch 0001 brings the collector to
# QNX on x86_64 and aarch64 without support for threads.
VERSION=8.2.12
TARBALL=https://github.com/ivmai/bdwgc/releases/download/v8.2.12/gc-8.2.12.tar.gz
SHA256=42e5194ad06ab6ffb806c83eb99c03462b495d979cda782f3c72c08af833cd4e
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-threads --enable-mmap --enable-munmap --enable-cplusplus
  --disable-static --disable-docs --with-libatomic-ops=none )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # The license is a section of the README; no file of its own is shipped.
  install -Dm644 "$S/README.md" "$STAGE$PREFIX/share/licenses/bdwgc/README.md"
}
