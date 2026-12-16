VERSION=8.3.001
# 8.3.001 = the 8.3 release tarball + GNU's official patches (patches/0000-gnu-official-patches.patch)
TARBALL=https://ftp.gnu.org/gnu/readline/readline-8.3.tar.gz
SHA256=fe5383204467828cd495ee8d1d3c037a7eba1389c22bc6a041f627976f9061cc
BUILDSYS=autotools
DEPS="ncurses"
# --with-shared-termcap-library: libreadline.so records libncursesw as needed, so programs that
# link only -lreadline (libimobiledevice's tools) find tgetent and friends.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --with-curses --with-shared-termcap-library )
# Cross-building, configure guesses chown() and strcoll() do not work: without
# HAVE_CHOWN root rewriting another user's history file left it owned by 0:0.
CONF_ENV=( ac_cv_func_chown_works=yes ac_cv_func_strcoll_works=yes )
