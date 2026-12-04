# wakaama: Eclipse Wakaama, an OMA Lightweight M2M (LwM2M) implementation in C -- CoAP,
# the LwM2M object model, client, server and bootstrap-server roles.
# Wakaama is meant to be compiled into an application (its options are chosen per
# program, and it has no install step), so what is installed here are upstream's
# example programs, each built with the library configuration it asks for:
#   lwm2mclient            LwM2M client over UDP
#   lwm2mclient_tinydtls   the same over DTLS (tinydtls, carried by Wakaama)
#   lwm2mserver            LwM2M server
#   bootstrap_server       LwM2M bootstrap server
# plus the public header (include/wakaama/liblwm2m.h) and the sources' place for a
# program that embeds it: share/doc/wakaama/README.md.
# Upstream makes no releases any more, only dated snapshot tags: the version is the
# date of the tag. The unit tests (CUnit) are not built.
VERSION=20260526; GIT=https://github.com/eclipse-wakaama/wakaama.git; REF=snapshots/2026-05-26
DEPS=""
BUILDSYS=custom
WAKAAMA_PROGRAMS="client/udp:lwm2mclient client/tinydtls:lwm2mclient_tinydtls server:lwm2mserver bootstrap_server:bootstrap_server"
do_configure() {
  local e
  for e in $WAKAAMA_PROGRAMS; do
    cmake -S "$S/examples/${e%%:*}" -B "$B/${e##*:}" -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF -DWAKAAMA_UNIT_TESTS=OFF || return 1
  done
}
do_build() {
  local e
  for e in $WAKAAMA_PROGRAMS; do cmake --build "$B/${e##*:}" -j"$(nproc)" || return 1; done
}
do_install() {
  local e
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/include/wakaama" "$STAGE$PREFIX/share/doc/wakaama"
  for e in $WAKAAMA_PROGRAMS; do
    install -m755 "$B/${e##*:}/${e##*:}" "$STAGE$PREFIX/bin/${e##*:}" || return 1
  done
  install -m644 "$S/include/liblwm2m.h" "$STAGE$PREFIX/include/wakaama/"
  install -m644 "$S/README.md" "$STAGE$PREFIX/share/doc/wakaama/"
}
