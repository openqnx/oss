# GNU debugger, running on the target. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=14.2
TARBALL=https://ftp.gnu.org/gnu/gdb/gdb-14.2.tar.xz
SHA256=2d4dd8061d8ded12b6c63f55e45344881e8226105f4d2a9b234040efa5ce7772
# Also linked at run time (found by scripts/gen-dependency-index): libiconv xxhash xz zstd
DEPS="gmp mpfr ncurses readline expat zlib libiconv xxhash xz zstd"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --with-system-readline --without-python --without-guile --disable-sim --with-expat --with-system-zlib --disable-werror )
# With Automake's silent rules, a bfd rule passes its "@echo" prefix to
# depcomp as the command ("@echo: command not found"); build verbosely.
do_build() { make -C "$B" -j"$(nproc)" V=1; }
# Patch 0001 is the aports patch without its two headers that are under a QNX
# commercial licence instead of the GPL (gdb/nto-share/dsmsgs.h and
# qnx_linkmap_note.h) and without the code built on them; the patch's own
# header lists every difference. Not in this build because of that:
#   - the "qnx" remote target (remote-nto.c): debugging a program on another
#     QNX machine through pdebug ("target qnx <device>", upload, download);
#   - the shared library list of a core file read from its QNT_LINK_MAP note.
#   - the program name of a core file, which the same note reader set. The
#     aports code takes a core file without that name for one of another
#     program and closes the executable; patch 0003 makes it keep the
#     executable given on the command line ("gdb <program> <core>").
# Kept: running and attaching to programs on the machine itself (nto-procfs),
# threads, registers, shared libraries of a live process. Core files open
# with the program named by the user; their libraries are found only as far
# as GDB's generic SVR4 lookup in the dumped memory gets.
# The QNX (nto) target code in the aports patch is guarded by __QNXTARGET__,
# which aports' APKBUILD defines on the command line.
CFLAGS_APPEND="-D__QNXTARGET__"
# Install gdb only (maybe-install-gdbserver does nothing here: gdbserver is
# not built for QNX). The top-level install also installs the
# libbfd, libopcodes and libctf that gdb builds for itself -- static archives
# and headers that are the binutils component's, which then had two owners.
do_install() { make -C "$B" DESTDIR="$STAGE" install-gdb maybe-install-gdbserver; }
# gdb's own include/ (md5.h, sha1.h) ahead of the staging tree's: libmd's
# staged md5.h otherwise hides include/md5.h and libiberty's md5.c fails on
# an undefined struct md5_ctx -- as for binutils.
CONF_ENV=( CPPFLAGS="-I$SRC_DIR/$NAME/include -D_QNX_SOURCE -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include"
  CFLAGS="-I$SRC_DIR/$NAME/include -D__QNXTARGET__ -D_QNX_SOURCE -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
