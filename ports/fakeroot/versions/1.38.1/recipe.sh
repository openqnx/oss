# fakeroot (run as fake root for packaging). Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=1.38.1
TARBALL=https://snapshot.debian.org/archive/debian/20260521T022817Z/pool/main/f/fakeroot/fakeroot_1.38.1.orig.tar.gz
SHA256=37c5063942efe2e2aeefd6e71ae2690bcb9b7d512c53bc6409b54d0730cbdac1
BUILDSYS=autotools
# configure cannot test which IPC works when cross compiling; fakeroot uses
# its TCP transport on QNX.
CONF_ARGS_EXTRA=( --disable-static --with-ipc=tcp )
# The wrapper preloads FAKEROOT_LIB=libfakeroot.so, the unversioned name that
# qnxpkg puts in fakeroot-dev (it is the link-time symlink); the runtime
# package carries only libfakeroot-0.so (libtool -release 0), so `fakeroot`
# failed on a target with "preload library not found". Point it at the real
# file. Its shebang is configure's $SHELL -- the build host's /bin/bash, which
# a QNX target does not have; the script is POSIX sh (Debian runs it so).
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  sed -i -e 's|^FAKEROOT_LIB=libfakeroot\.so$|FAKEROOT_LIB=libfakeroot-0.so|' \
         -e '1s|^#!.*|#!/bin/sh|' "$STAGE$PREFIX/bin/fakeroot"
  grep -q '^FAKEROOT_LIB=libfakeroot-0.so$' "$STAGE$PREFIX/bin/fakeroot"
}
