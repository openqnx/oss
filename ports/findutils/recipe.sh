# GNU findutils. The SDP has its own find and xargs; these
# install in /usr/local/bin (-printf, -regex, -newerXY, -execdir, xargs -P).
VERSION=4.11.0
TARBALL=https://ftp.gnu.org/gnu/findutils/findutils-4.11.0.tar.xz
SHA256=bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --without-selinux )
# 0001: QNX has no mount table; list the mounted file systems from
# /proc/mount (find -fstype, -mount, -xdev).
# QNX does not implement SA_RESTART and does not define it. xargs asks for it
# only on the SIGUSR1/SIGUSR2 handlers that change -P at run time; 0 leaves
# those handlers without it.
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DSA_RESTART=0 -DO_SEARCH=O_DIRECTORY"
# QNX's faccessat() fails with flags (AT_EACCESS): use gnulib's own.
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
# In QNX the "C" locale is UTF-8 too (MB_CUR_MAX 6). configure guesses, when
# cross-compiling, that mbrtowc() needs the replacement that takes each byte of
# the C locale as a character; with it a regular expression with a character
# outside ASCII matched nothing.
CONF_ENV=( gl_cv_func_mbrtowc_C_locale_sans_EILSEQ=yes gl_cv_func_mbrtoc32_C_locale_sans_EILSEQ=yes
  ac_cv_func_faccessat=no gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
