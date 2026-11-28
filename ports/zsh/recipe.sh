# Z shell. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=5.9.2
TARBALL=https://downloads.sourceforge.net/project/zsh/zsh/5.9.2/zsh-5.9.2.tar.xz
SHA256=36fa734374b44783582cec09bcd67822e2f992c779ec1624ab5596df078d2f81
# Also linked at run time (found by scripts/gen-dependency-index): libiconv
DEPS="ncurses pcre2 libiconv"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-multibyte --with-tcsetpgrp --disable-gdbm )
