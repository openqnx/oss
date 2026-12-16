# fakeroot (run as fake root for packaging). 1.38.1, the version of the QNX
# Everywhere 8.0.4r1 image, is kept in versions/1.38.1.
# 2.x: the release tarball no longer carries a generated configure (it has
# meson.build as well); qnxbuild runs autoreconf -fi on configure.ac, which
# needs autoconf >= 2.71. New in 2.x: an nftw() wrapper (QNX has nftw), and
# the stat symbol wrappers moved to libfakeroot_time64_entry.c (patch 0004).
VERSION=2.1.4
TARBALL=https://snapshot.debian.org/archive/debian/20260710T022047Z/pool/main/f/fakeroot/fakeroot_2.1.4.orig.tar.xz
SHA256=0822bd5a9f0cf19d2ba0546b88b0432d4d3d9917db62c57b74044ccadba06e49
BUILDSYS=autotools
# configure cannot test which IPC works when cross compiling; fakeroot uses
# its TCP transport on QNX. --with-sh sets the wrapper's shebang (2.x), which
# otherwise is the build host's $CONFIG_SHELL or /bin/sh.
CONF_ARGS_EXTRA=( --disable-static --with-ipc=tcp --with-sh=/bin/sh )
# The wrapper preloads FAKEROOT_LIB=libfakeroot.so, the unversioned name that
# qnxpkg puts in fakeroot-dev (it is the link-time symlink); the runtime
# package carries only libfakeroot-0.so (libtool -release 0), so `fakeroot`
# failed on a target with "preload library not found". Point it at the real
# file. Its shebang is forced to /bin/sh as well (1.x took configure's $SHELL,
# the build host's /bin/bash, which a QNX target does not have; the script is
# POSIX sh, Debian runs it so).
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  sed -i -e 's|^FAKEROOT_LIB=libfakeroot\.so$|FAKEROOT_LIB=libfakeroot-0.so|' \
         -e '1s|^#!.*|#!/bin/sh|' "$STAGE$PREFIX/bin/fakeroot"
  grep -q '^FAKEROOT_LIB=libfakeroot-0.so$' "$STAGE$PREFIX/bin/fakeroot"
}
