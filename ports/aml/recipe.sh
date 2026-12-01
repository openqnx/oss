# aml: "another main loop", a small event loop library for C: file descriptor
# handlers, timers, tickers, signals, idle callbacks and a thread pool for
# deferred work. neatvnc and wayvnc are built on it.
VERSION=1.0.0; GIT=https://github.com/any1/aml.git; REF=v1.0.0
DEPS=""
BUILDSYS=meson
# Builds unchanged: of upstream's two backends (epoll, kqueue) the epoll one
# is chosen, on the SDP's epoll, timerfd and signalfd libraries.
MESON_ARGS_EXTRA=( -Dexamples=false )
