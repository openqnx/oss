# nanomq: MQTT broker for edge devices (MQTT 3.1.1 and 5.0, built on NNG). Ported by request; see ports/nanomq/README.md.
# NNG_HAVE_EPOLL=OFF: QNX's epoll has no EPOLLONESHOT, which NNG's epoll poller needs, so NNG
# uses its poll() poller instead.
VERSION=0.25.7; GIT=https://github.com/nanomq/nanomq.git; REF=0.25.7
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DNNG_TESTS=OFF -DNNG_HAVE_EPOLL=OFF -DNNG_HAVE_EPOLL_CREATE1=OFF )
# nanomq links its own NNG fork (NanoNNG) statically. Its development files (include/nng,
# libnng.a, cmake/nng) would replace those of the nng component, and nanomq's own headers serve
# only its build, so only the broker, the command-line tool and the sample configurations go in.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  rm -rf "$STAGE$PREFIX/include" "$STAGE$PREFIX/lib/libnng.a" "$STAGE$PREFIX/lib/cmake" "$STAGE$PREFIX/share/nanomq/cmake"
  rmdir "$STAGE$PREFIX/share/nanomq" "$STAGE$PREFIX/lib" 2>/dev/null || true
}
