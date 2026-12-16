# GNU m4. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=1.4.21
# Also linked at run time (found by scripts/gen-dependency-index): libiconv
DEPS="libiconv"
TARBALL=https://ftp.gnu.org/gnu/m4/m4-1.4.21.tar.xz
SHA256=f25c6ab51548a73a75558742fb031e0625d6485fe5f9155949d6486a2408ab66
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls )
# gnulib's vasnprintf (behind xprintf, xasprintf and m4's own format) adds a
# "%n" to the format it hands snprintf unless configure knows that snprintf
# returns the C99 byte count and always NUL-terminates. A cross build cannot
# run those checks and guesses "no" for a QNX host. With optimisation (-O2,
# the autotools default here since 2026-12-11) this package's config.h turns
# on _FORTIFY_SOURCE=2, and QNX's __snprintf_chk then aborts on the "%n"
# (__fortify_fail_fmt_n in libc). m4 1.4.21-r3 died that way with "internal
# error detected ... abort" in "m4 --help" (so autom4te refused it: "need GNU
# m4 1.4 or later") and under bison. QNX's snprintf is C99 in both respects.
CONF_ENV=( gl_cv_func_snprintf_retval_c99=yes gl_cv_func_snprintf_truncation_c99=yes )
