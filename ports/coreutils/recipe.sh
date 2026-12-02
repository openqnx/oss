# GNU coreutils. The SDP has its own versions of most of these; these install in /usr/local/bin with the GNU options scripts
# written on Linux expect.
VERSION=9.12
TARBALL=https://ftp.gnu.org/gnu/coreutils/coreutils-9.12.tar.xz
SHA256=a480198559733e9b3da999e90543ac6f888a2caa544d8d664c5a1f17e528e210
DEPS="gmp libiconv"
# gmp: expr and factor work on numbers of any size, as on Linux; libiconv: gnulib's
# character-set conversion (unicode output of printf, ls and others).
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --without-selinux --disable-acl --disable-xattr --disable-libcap --without-openssl --enable-no-install-program=pinky )
# pinky is not built: without a host field in the utmp record (QNX has
# none), pinky.c 9.12 does not compile ('include_where' undeclared).
# 0001: QNX has no mount table; list the mounted file systems from
# /proc/mount (df, stat, and the mount-point checks of cp, du, rm).
# 0002: <sys/time.h> for struct timeval in gnulib's boot-time code (uptime,
# who -b).
# 0003: mknod: makedev() takes three arguments on QNX.
# configure's link tests see libm and libsocket in LDFLAGS and conclude that
# frexp(), ldexp(), copysign() and sysctl() need no library; the programs are
# then linked with those libraries ahead of the objects and libcoreutils.a,
# where the linker drops them again. Name them in LIBS, which comes last.
# tail -f polls the file instead of using inotify: QNX's inotify works only
# while the fsevmgr service runs, which a target need not have started.
# QNX's faccessat() fails with flags (AT_EACCESS): gnulib's canonicalize
# (realpath, readlink -f, cp, ...) then takes every directory in a path with
# ".." as missing. Without HAVE_FACCESSAT gnulib uses stat() there and its
# own faccessat() elsewhere.
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
# wc -l crashed (SIGSEGV): wc, like other programs here, keeps its 256 KiB
# I/O buffer (IO_BUFSIZE) on the stack, more than half of the 512 KiB main
# stack a QNX program gets by default. -z stack-size gives the programs the
# 8 MiB they have on Linux (with -z noexecstack, as in ports/cups).
CONF_ENV=( LIBS="-lsocket -lm" ac_cv_func_inotify_init=no ac_cv_header_sys_inotify_h=no ac_cv_func_faccessat=no gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so it opens
# directories without O_DIRECTORY, and QNX then refuses fchdir()/openat() on
# such a descriptor with ENOTDIR ("Not a directory"; the same as in tar).
CFLAGS_APPEND="-DO_SEARCH=O_DIRECTORY"
LDFLAGS_APPEND="-Wl,-z,stack-size=8388608 -Wl,-z,noexecstack"
# 0004: numfmt keeps copies of nl_langinfo()'s answers (one static buffer on QNX).
