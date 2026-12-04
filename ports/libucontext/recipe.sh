# libucontext: getcontext/makecontext/swapcontext/setcontext for user-space
# context switching (coroutines, green threads), which QNX's libc does not
# have. Ported by request; see ports/libucontext/README.md.
# freestanding=true: libucontext's own ucontext types, not the SDP's
# <ucontext.h>, whose mcontext_t is QNX's register layout and not the one the
# assembly here saves and restores. export_unprefixed=false: only the
# libucontext_* names are exported, so nothing mixes them with the SDP's types.
# build_posix (libucontext_posix) is left out: it wraps the unprefixed names.
VERSION=1.5.2; GIT=https://github.com/kaniini/libucontext.git; REF=libucontext-1.5.2
DEPS=""
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dfreestanding=true -Dexport_unprefixed=false -Dbuild_posix=false )
