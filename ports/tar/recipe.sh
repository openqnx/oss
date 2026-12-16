# GNU tar. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=1.35
# Also linked at run time (found by scripts/gen-dependency-index): libiconv
DEPS="libiconv"
TARBALL=https://ftp.gnu.org/gnu/tar/tar-1.35.tar.xz
SHA256=4d62ff37342ec7aed748535323930c7cf94acf71c3591882b26a7ea50f3edc16
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls )
# The libiconv component's <iconv.h> renames iconv_open to libiconv_open, so
# link that library explicitly.
CONF_ENV=( LIBS="-liconv" )
# gnulib's vasnprintf (behind xprintf, xasprintf and m4's own format) adds a
# "%n" to the format it hands snprintf unless configure knows that snprintf
# returns the C99 byte count and always NUL-terminates. A cross build cannot
# run those checks and guesses "no" for a QNX host. With optimisation (-O2,
# the autotools default here since 2026-12-11) tar is built fortified -- the
# 1.35-r2 binary calls __snprintf_chk from vasnprintf with that "%n" -- and
# QNX's __snprintf_chk aborts on a "%n" (__fortify_fail_fmt_n in libc), as
# m4 1.4.21-r3 did in "m4 --help". QNX's snprintf is C99 in both respects.
CONF_ENV+=( gl_cv_func_snprintf_retval_c99=yes gl_cv_func_snprintf_truncation_c99=yes )
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so save_cwd()
# opens "." without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# that descriptor with ENOTDIR (hazards 25, 120): every *at() emulation that
# returns to the start directory died with "failed to return to initial
# working directory: Not a directory".
CFLAGS_APPEND="-DO_SEARCH=O_DIRECTORY"
