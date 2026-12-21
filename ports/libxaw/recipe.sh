# libxaw: the X Athena Widgets (libXaw7) -- the Xt widget set of xterm, xedit,
# xfontsel and other classic X clients: labels, buttons, menus, scrollbars,
# text editing widgets.
VERSION=1.0.16
# Release tarball, signed by its maintainer (libXaw-1.0.16.tar.xz.sig,
# key 1988 2D92 DDA4 C400 C22C 0D56 CC2A F447 2167 BE03, Good signature 2026-12-21).
TARBALL=https://xorg.freedesktop.org/releases/individual/lib/libXaw-1.0.16.tar.xz
SHA256=731d572b54c708f81e197a6afa8016918e2e06dfd3025e066ca642a5b8c39c8f
DEPS="libx11 libxext libxt libxmu libxpm xorgproto"
BUILDSYS=autotools
# --disable-xaw6: only libXaw7 (the current API, with XPM pixmap support,
# what xterm and every maintained client links). libXaw6 is the 1994-era
# binary-compatibility library for programs linked to libXaw.so.6 back then.
# --disable-specs and no xmlto/fop/xsltproc: the specification is a DocBook
# document built with host tools; the API is described by the man pages.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-xaw6
                  --disable-specs --without-xmlto --without-fop --without-xsltproc )
