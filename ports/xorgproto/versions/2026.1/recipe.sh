VERSION=2026.1; GIT=https://gitlab.freedesktop.org/xorg/proto/xorgproto.git; REF=xorgproto-2026.1
# Headers only (2024.1 kept in versions/). 2026.1 adds _X_FALLTHROUGH
# (Xfuncproto.h) and keysyms, includes <poll.h> instead of <sys/poll.h> in
# Xpoll.h (QNX has both), and widens one pad field in xf86vmproto.h to
# match its sz_ constant -- only the X server side (xwayland) reads it.
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dlegacy=false )
