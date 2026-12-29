# tinymembench: memory bandwidth of plain C, SSE2/AVX or NEON copy and fill
# loops and of the C library, and the latency of random reads for growing
# block sizes. The frame buffer part is for Linux's /dev/fb0 only.
VERSION=0.4; GIT=https://github.com/ssvb/tinymembench.git; REF=v0.4
BUILDSYS=custom
do_build() {
  cp -a "$S/." "$B/" && make -C "$B" CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" CFLAGS="-D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS"
}
do_install() { install -Dm755 "$B/tinymembench" "$STAGE$PREFIX/bin/tinymembench"; }
