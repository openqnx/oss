# haproxy: a TCP and HTTP proxy and load balancer (HTTP/1, 2 and 3, TLS,
# health checks, stick tables, Lua, a statistics page). 3.4 is the newest
# long-term support branch.
VERSION=3.4.11
TARBALL=https://www.haproxy.org/download/3.4/src/haproxy-3.4.11.tar.gz
SHA256=1aa2b702e4a8a9ee59840cfc93ee267df0184b8d8405807c54795ef91972efb7
DEPS="openssl pcre2 lua libxcrypt"
BUILDSYS=custom
# The Makefile builds in the source tree: build in a copy.
do_configure() { cp -a "$S/." "$B/"; }
# TARGET=generic with what QNX has. poll() is the poller: QNX's epoll emulation
# lacks EPOLLET and EPOLLRDHUP. No CPU binding (USE_CPU_AFFINITY), which is
# written for other systems; patch 0001 still starts a thread for each CPU.
# -fwrapv is what haproxy's code relies on; its Makefile tests for it in a way
# qcc does not answer.
HAPROXY_MAKE=( TARGET=generic IGNOREGIT=1 V=1
  CC="qcc -V$QCC_TARGET" ARCH_FLAGS=
  CFLAGS="-fwrapv -D_QNX_SOURCE -I$STAGE_SYSROOT$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
  LDFLAGS="-L$STAGE_SYSROOT$PREFIX/lib -Wl,-rpath-link,$STAGE_SYSROOT$PREFIX/lib"
  ADDLIB="-lsocket -lm" THREAD_LDFLAGS=
  USE_THREAD=1 USE_GETADDRINFO=1 USE_ACCEPT4=1 USE_LIBCRYPT=1 USE_CRYPT_H=1
  USE_OPENSSL=1 USE_QUIC=1 USE_PROMEX=1
  USE_PCRE2=1 PCRE2_CONFIG=false PCRE2DIR="$STAGE_SYSROOT$PREFIX"
  USE_LUA=1 LUA_INC="$STAGE_SYSROOT$PREFIX/include/lua5.5" LUA_LIB="$STAGE_SYSROOT$PREFIX/lib" LUA_LIB_NAME=lua5.5 )
do_build() { make -k -C "$B" -j"$(nproc)" "${HAPROXY_MAKE[@]}"; }
do_install() {
  make -C "$B" "${HAPROXY_MAKE[@]}" DESTDIR="$STAGE" PREFIX="$PREFIX" DOCDIR="$PREFIX/share/doc/haproxy" install
  # Two scripts for a master process under systemd, which need socat and bash.
  rm -f "$STAGE$PREFIX"/sbin/haproxy-dump-certs "$STAGE$PREFIX"/sbin/haproxy-reload
  install -d "$STAGE$PREFIX/share/haproxy/examples"
  install -m644 "$S"/examples/*.cfg "$STAGE$PREFIX/share/haproxy/examples/"
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/haproxy/LICENSE"
}
