# xcb-util-keysyms: XCB's keysym helpers (libxcb-keysyms) -- the keyboard
# mapping of an X display as a table, and key code <-> keysym lookups on it.
# xcb-imdkit (the XIM protocol library of fcitx5) and fcitx5's X11 support use it.
VERSION=0.4.1
TARBALL=https://xorg.freedesktop.org/releases/individual/xcb/xcb-util-keysyms-0.4.1.tar.xz
SHA256=7c260a5294412aed429df1da2f8afd3bd07b7cba3fec772fba15a613a6d5c638
# xorgproto: <X11/keysymdef.h> and the xproto pkg-config file configure asks for.
DEPS="libxcb xorgproto"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --disable-static )
