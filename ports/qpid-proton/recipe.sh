# qpid-proton: AMQP 1.0 messaging library (C core and C++ API) with the proactor I/O framework. Ported by request; see ports/qpid-proton/README.md.
VERSION=0.41.1; GIT=https://github.com/apache/qpid-proton.git; REF=0.41.1
# libuv: the proactor (connections, timers, listeners). Proton's epoll proactor
# rearms every event with EPOLLONESHOT, which QNX's epoll does not implement;
# the libuv proactor is the portable one. OpenSSL: TLS for AMQPS.
DEPS="libuv openssl"
BUILDSYS=cmake
# ENABLE_LINKTIME_OPTIMIZATION=OFF: on by default, and CMake refuses it for qcc
# ("doesn't support IPO for current compiler").
# Only the C++ binding (no Python, Ruby or Go); no Cyrus SASL (not ported),
# Proton's built-in ANONYMOUS/PLAIN/EXTERNAL mechanisms remain. The command
# line tools are kept, the examples are not installed.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DENABLE_LINKTIME_OPTIMIZATION=OFF -DPROACTOR=libuv
                   -DSSL_IMPL=openssl -DSASL_IMPL=none -DBUILD_BINDINGS=cpp -DBUILD_EXAMPLES=OFF
                   -DENABLE_WARNING_ERROR=OFF -DENABLE_FUZZ_TESTING=OFF -DENABLE_BENCHMARKS=OFF )
