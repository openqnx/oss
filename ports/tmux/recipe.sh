VERSION=3.8a
TARBALL=https://github.com/tmux/tmux/releases/download/3.8a/tmux-3.8a.tar.gz
SHA256=fabf29af2d69e2760f3d07aed912f281907290a25ec4459e31e4b8cff154d0c9
DEPS="libevent ncurses"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-utf8proc --enable-static=no )
# tmux calls regcomp/regexec, which QNX keeps in libregex rather than libc.
CONF_ENV=( LIBS="-lregex" )
