VERSION=5.3.9
# 5.3.9 = the 5.3 release tarball + GNU's official patches (patches/0000-gnu-official-patches.patch)
TARBALL=https://ftp.gnu.org/gnu/bash/bash-5.3.tar.gz
SHA256=0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba
# Also linked at run time (found by scripts/gen-dependency-index): libiconv
DEPS="ncurses readline libiconv"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --without-bash-malloc --disable-nls --with-installed-readline --with-curses )
# A cross build cannot test the target: configure took /dev/fd, /dev/stdin
# and "no named pipes" from guesses. QNX has no /dev/fd (and /dev/stdout
# cannot be opened), but FIFOs work: with these answers bash makes
# <( ) and >( ) from named pipes and handles /dev/fd/N, /dev/stdin,
# /dev/stdout and /dev/stderr in redirections itself.
CONF_ENV=( bash_cv_dev_fd=absent bash_cv_dev_stdin=absent bash_cv_sys_named_pipes=present )
# regcomp/regexec live in libregex on QNX: without it configure finds no
# regexec and [[ string =~ regex ]] is compiled out ("conditional binary
# operator expected").
LDFLAGS_APPEND="-lregex"
