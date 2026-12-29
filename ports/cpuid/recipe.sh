# cpuid: everything the CPUID instruction says about each CPU, decoded:
# model and process, features, caches, TLBs, topology, frequencies.
# "cpuid -1" for one CPU, "cpuid -r" for the raw values.
VERSION=20260503
TARBALL=http://www.etallen.com/cpuid/cpuid-20260503.src.tar.gz
SHA256=8ee10fb48d4aa20c484a75d6852883710286ed2975c314bda6d0b0383908cbfe
ARCHES_SUPPORTED="x86_64"   # an x86 instruction
BUILDSYS=custom
do_build() {
  mkdir -p "$B" && cd "$S" && \
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall $QNX_PREFIX_MAP_FLAGS -D_FILE_OFFSET_BITS=64 \
    -DVERSION="$VERSION" -o "$B/cpuid" cpuid.c -lregex
}
# cpuinfo2cpuid, which reads a Linux /proc/cpuinfo, is not installed.
do_install() {
  install -Dm755 "$B/cpuid" "$STAGE$PREFIX/bin/cpuid" && \
  install -Dm644 "$S/cpuid.man" "$STAGE$PREFIX/share/man/man1/cpuid.1"
}
