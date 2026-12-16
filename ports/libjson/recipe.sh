# vincenthz/libjson: a small streaming JSON parser/printer in C. No releases;
# pinned to the last commit.
VERSION=0.8-git-20260512; GIT=https://github.com/vincenthz/libjson.git; COMMIT=da08310c7a7b7919205425dfa9469d89accb7aee
BUILDSYS=custom
do_build() { cp -a "$S/." "$B/" && make -C "$B" CC="qcc -V$QCC_TARGET" CFLAGS="-O2 -fPIC -D_QNX_SOURCE" PREFIX="$PREFIX"; }
# Static library only. Upstream's shared library is named libjson.so.1, and so
# is QNX's own JSON library (/proc/boot or /lib, <sys/json.h>): a different
# library with a different API. The loader takes LD_LIBRARY_PATH before
# anything else, so with /usr/local/lib on it every QNX program that needs
# QNX's libjson.so.1 would get this one and fail on json_decoder_*/
# json_encoder_*. dlt-daemon, the user of this port, links the archive.
do_install() {
  make -C "$B" PREFIX="$PREFIX" DESTDIR="$STAGE" install-lib || return 1
  rm -f "$STAGE$PREFIX"/lib/libjson.so*
}
