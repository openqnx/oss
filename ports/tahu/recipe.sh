# tahu: Eclipse Tahu, the reference implementation of Sparkplug B -- the C core
# library (c/core): building and reading Sparkplug payloads (protobuf, with the
# nanopb files Tahu carries) for an MQTT client such as mosquitto or Paho.
# Only the C library is built; the Java, Python, JavaScript and C# versions and the
# examples are not. Upstream's Makefile has no install step and names no soname:
# the library is linked here as libtahu.so.1 and the headers go to include/tahu/
# (among them nanopb's pb.h, which must not shadow another nanopb in include/).
VERSION=1.0.23; GIT=https://github.com/eclipse-tahu/tahu.git; REF=v1.0.23
DEPS=""
BUILDSYS=custom
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/c/core/." "$B/" && cd "$B" || return 1
  make lib/libtahu.so CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" \
       CFLAGS="-O2 -fPIC -D_QNX_SOURCE -Iinclude/" LDFLAGS="-shared -Wl,-soname,libtahu.so.1"
}
do_install() {
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include/tahu"
  install -m755 "$B/lib/libtahu.so" "$STAGE$PREFIX/lib/libtahu.so.$VERSION"
  ln -sfn libtahu.so.$VERSION "$STAGE$PREFIX/lib/libtahu.so.1" && ln -sfn libtahu.so.1 "$STAGE$PREFIX/lib/libtahu.so"
  install -m644 "$B"/include/*.h "$STAGE$PREFIX/include/tahu/"
}
