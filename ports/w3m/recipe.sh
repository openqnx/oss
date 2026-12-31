# w3m: a web browser and pager for the terminal: tables, frames, forms, tabs,
# cookies, HTTPS; "w3m -dump page.html" prints a page as text.
#
# The source is the w3m that Debian maintains (tats/w3m): the last release of
# the original project, 0.5.3, is of 2011.
VERSION=0.5.3+git20230121
TARBALL=https://github.com/tats/w3m/archive/refs/tags/v0.5.3%2Bgit20230121.tar.gz
SHA256=fdc7d55d3c0104db26aa9759db34f37e5eee03f44c868796e3bbfb8935c96e39
DEPS="bdwgc ncurses openssl zlib"
BUILDSYS=autotools
# A run test: QNX has the POSIX setpgrp(void).
CONF_ENV=( ac_cv_func_setpgrp_void=yes )
CONF_ARGS_EXTRA=( --with-gc="$STAGE$PREFIX" --with-ssl="$STAGE$PREFIX" --with-termlib=ncurses
  --sysconfdir=/usr/local/etc
  # Pictures in the terminal need imlib2 or GTK 2 and X11.
  --disable-image --disable-nls
  --with-editor=/usr/local/bin/nano --with-browser=/usr/local/bin/xdg-open )
# mktable makes tables during the build and has to run on the build machine:
# compile it there, with malloc() in place of the garbage collector, and tell
# make (-o) not to make it again.
do_build() {
  local h="$B/buildhost"; mkdir -p "$h"
  cat > "$h/gc.h" <<'EOF'
#include <stdlib.h>
#define GC_INIT() ((void)0)
#define GC_malloc(n) calloc(1, n)
#define GC_MALLOC(n) calloc(1, n)
#define GC_MALLOC_ATOMIC(n) calloc(1, n)
#define GC_REALLOC(p, n) realloc(p, n)
#define GC_free(p) free(p)
EOF
  gcc -w -O1 -I"$h" -I"$B" -I"$S" -I"$S/libwc" -DDUMMY -o "$B/mktable" \
    "$S/mktable.c" "$S/entity.c" "$S/Str.c" "$S/hash.c" "$S/myctype.c" || return 1
  make -k -C "$B" -o mktable all
}
do_install() {
  make -C "$B" -o mktable DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/w3m/COPYING"
}
