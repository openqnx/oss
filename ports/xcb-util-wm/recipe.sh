# xcb-util-wm: XCB's window-manager helpers -- libxcb-icccm (ICCCM properties:
# WM_NAME, WM_HINTS, WM_NORMAL_HINTS, ...) and libxcb-ewmh (the _NET_* hints).
# fcitx5's X11 windows (candidate list, menus, tray icon) set their hints with it.
VERSION=0.4.2
TARBALL=https://xorg.freedesktop.org/releases/individual/xcb/xcb-util-wm-0.4.2.tar.xz
SHA256=62c34e21d06264687faea7edbf63632c9f04d55e72114aa4a57bb95e4f888a0b
DEPS="libxcb"
BUILDSYS=autotools
# The EWMH atom tables (ewmh.c, xcb_ewmh.h) are generated with the build
# machine's m4, which configure finds by itself.
CONF_ARGS_EXTRA=( --enable-shared --disable-static )
