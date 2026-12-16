VERSION=2.1.0; GIT=https://github.com/nanomsg/nng.git; REF=v2.1.0
# nng 2 changes the API (docs/ref/migrate/nng1.md: nng_init() is required,
# nng_close -> nng_socket_close, NNG_FLAG_ALLOC and the per-protocol headers
# are gone) and the soname (libnng.so.1 -> libnng.so.2). 1.9.0 is kept in
# versions/1.9.0; nothing here links nng (nanomq builds its own fork).
# QNX 8 epoll (libepoll) has no EPOLLONESHOT, which nng's epoll poller is
# built on. nng picks its poller from what it detects, so pre-answer the epoll
# probe as "absent" and it falls back to the portable poll() poller. nng 2
# also lets the poller be named (NNG_POLLQ_POLLER): poll, said both ways.
# (QNX has no kqueue either, which 2.x would prefer to epoll.)
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DNNG_TESTS=OFF -DNNG_TOOLS=ON -DNNG_ENABLE_NNGCAT=ON
                   -DNNG_HAVE_EPOLL=OFF -DNNG_POLLQ_POLLER=poll )
