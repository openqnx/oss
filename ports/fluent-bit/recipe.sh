# fluent-bit: log and metrics processor and forwarder (inputs: tail, syslog, TCP, HTTP, CPU/memory ...; outputs: HTTP, Elasticsearch/OpenSearch, Loki, Prometheus, file, stdout ...). Ported by request; see ports/fluent-bit/README.md.
VERSION=5.2.2; GIT=https://github.com/fluent/fluent-bit.git; REF=v5.2.2
# OpenSSL for TLS; c-ares (DNS) from its own port, which carries the QNX
# epoll fix the bundled copy lacks (FLB_PREFER_SYSTEM_LIB_CARES). The other
# libraries it uses (msgpack, monkey, nghttp2, sqlite, zstd, ...) are bundled
# with it and linked in statically. libyaml (YAML configuration files) is
# not bundled: it comes from its own port.
DEPS="openssl c-ares libyaml"
BUILDSYS=cmake
# FLB_EVENT_LOOP_POLL: the epoll backend needs EPOLLONESHOT-style flags QNX's
# epoll lacks; poll() is the portable backend.
# Off, as not on QNX or not needed: LuaJIT scripting (the bundled LuaJIT
# build runs a host buildvm), WASM, Kafka (librdkafka), Go plugins, Zig,
# inotify (in_tail then polls with stat()), backtraces (libbacktrace),
# jemalloc, the examples and the shared library (the program is the port).
# in_serial is off: it is written for Linux termios (CRTSCTS, B230400 and
# up), which QNX spells differently (IHFLOW/OHFLOW).
# FLB_USE_SIMDUTF=No: the bundled simdutf's x86 AVX2 kernels do not build
# with QNX's compiler setup; only the UTF-16 encoder needs it.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DFLB_RELEASE=Yes -DFLB_DEBUG=No -DFLB_EXAMPLES=No -DFLB_SHARED_LIB=No
                   -DFLB_EVENT_LOOP_POLL=Yes -DFLB_LUAJIT=No -DFLB_WASM=No -DFLB_KAFKA=No -DFLB_PROXY_GO=No
                   -DFLB_ZIG=No -DFLB_INOTIFY=No -DFLB_BACKTRACE=No -DFLB_JEMALLOC=No -DFLB_USE_SIMDUTF=No
                   -DFLB_UNICODE_ENCODER=No -DFLB_TLS=Yes -DFLB_PREFER_SYSTEM_LIB_CARES=Yes -DFLB_IN_SERIAL=No -DFLB_TESTS_RUNTIME=No -DFLB_TESTS_INTERNAL=No )
