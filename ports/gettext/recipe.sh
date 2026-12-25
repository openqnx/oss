VERSION=1.0
TARBALL=https://ftp.gnu.org/gnu/gettext/gettext-1.0.tar.gz
SHA256=85d99b79c981a404874c02e0342176cf75c7698e2b51fe41031cf6526d974f1a
BUILDSYS=autotools
# ncurses: libtextstyle links it for terminal styling. Undeclared, gettext built
# before ncurses in a from-scratch run and picked up the SDP's prebuilt copy
# (soname libncursesw.so.1 against our .so.6). ncurses itself needs nothing here,
# so there is no cycle.
# NOT libxml2: this builds --with-included-libxml, so gettext uses its own
# bundled copy and never links ours. Declaring it created the workspace's only
# dependency cycle -- xz -> gettext -> libxml2 -> xz -- which was invisible
# while everything was already built (the stamps short-circuit the recursion)
# and recursed until the shell segfaulted on the first from-scratch build on a
# new machine.
# Also linked at run time (found by scripts/gen-dependency-index): libiconv libunistring
DEPS="ncurses libiconv libunistring"
# --enable-nls (was --disable-nls): with NLS off, gettext installs no libintl at
# all, and 56 staged libraries silently linked the SDP's prebuilt libintl.so.1
# instead -- the one thing this workspace must never do.  scripts/check-sdp-leak
# could not see it, because it only flagged sonames we had also staged; it now
# works from an allowlist of genuine OS libraries.
#
# gt_cv_func_printf_posix=yes: gettext asks whether printf supports positional
# arguments ("%2$s") by RUNNING a probe, which a cross build cannot do, so it
# assumes no and its <libintl.h> then does "#define printf libintl_printf".
# That macro renames members of any C++ class with a printf method -- WebKit's
# WTF::PrintStream fails to compile against the SDP's header for exactly this
# reason.  QNX does support positional arguments; verified on the target:
#   snprintf(b, n, "%2$s-%1$s", "a", "b")  ->  "b-a"
#
# gt_cv_libjson_c=no gt_cv_libcurl=no (read by patches/0002): gettext 1.0 builds
# its "spit" tool in C against libcurl and libjson-c when both happen to be
# staged, and installs it as the Python script when not.  Always the script:
# the result must not depend on the order components were built in, and
# gettext comes before both in a from-scratch build.  spit needs python3 on
# the target to run; nothing else in gettext does.
CONF_ENV=( gt_cv_func_printf_posix=yes gt_cv_libjson_c=no gt_cv_libcurl=no )
# gnulib has no O_SEARCH on QNX and falls back to O_RDONLY, so save_cwd()
# and the fdopendir()/*at() emulations open directories without O_DIRECTORY,
# which QNX then refuses with ENOTDIR (hazards 25, 120).  patches/0001 keeps
# getcwd() off its openat("..") walk for the same reason: msgfmt -o could not
# write any file ("error while opening ... for writing: Not a directory").
CFLAGS_APPEND="-DO_SEARCH=O_DIRECTORY"
# --disable-d --disable-modula2: the D and Modula-2 bindings of libintl (new in
# gettext 0.25) are built when configure finds gdc or gm2; those would be
# the build machine's compilers, not ones for QNX.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-java --disable-csharp
                  --disable-d --disable-modula2
                  --enable-nls --without-emacs --disable-openmp --with-included-libxml )
