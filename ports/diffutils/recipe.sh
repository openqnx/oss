# GNU diffutils. The SDP has its own diff and cmp; these install
# in /usr/local/bin (diff3, sdiff, --color, unified-diff options of GNU diff).
VERSION=3.12
TARBALL=https://ftp.gnu.org/gnu/diffutils/diffutils-3.12.tar.xz
SHA256=7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls )
# configure runs a test program to see whether strcasecmp() compares ASCII
# letters correctly in a multibyte locale (broken on some old systems); a
# cross build cannot run it. QNX's strcasecmp() is the plain ASCII one.
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
CONF_ENV=( gl_cv_func_strcasecmp_works=yes gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes HELP2MAN=true )
# QNX does not implement SA_RESTART and does not define it; diffutils has
# code for such hosts (it retries a read() that fails with EINTR itself),
# selected by SA_RESTART being 0.
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DSA_RESTART=0 -DO_SEARCH=O_DIRECTORY"
# 0001: a directory named on the command line is opened again with
# O_DIRECTORY (fdopendir() and openat() need it on QNX).
# HELP2MAN=true: patch 0001 makes man/diff.1 out of date, and its rule runs
# the freshly built diff through help2man, which a cross build cannot do; the
# tarball's page is kept (the patch changes no --help text).
