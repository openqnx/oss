# xfce4-dev-tools: what Xfce modules bootstrap and build with -- the XDT_*
# autoconf macros (XDT_CHECK_PACKAGE, XDT_FEATURE_DEBUG, XDT_I18N, ...),
# xdt-autogen (the autogen.sh of every Xfce module), xdt-csource (data to
# C arrays, GLib), xdt-gen-visibility and xdt-check-abi (Python). Version
# as in QNX's own package list.
VERSION=4.21.3
# 4.21.3 is released as .tar.xz (4.21.2 and before: .tar.bz2).
TARBALL=https://archive.xfce.org/src/xfce/xfce4-dev-tools/4.21/xfce4-dev-tools-4.21.3.tar.xz
SHA256=e3137493ed47e36a4a177843e9043c7959eaf412e50600de4ab62d3454f50902
# glib: xdt-csource.
DEPS="glib"
# xdt-autogen requires make and runs autoreconf/aclocal/automake (and
# intltoolize, glib-gettextize or gtkdocize when a project uses them);
# xdt-gen-visibility and xdt-check-abi are Python scripts.
RUNTIME_DEPS="autoconf automake make python3"
# 4.21.3 dropped the autotools build for Meson. The XDT_* macros and
# xdt-autogen are still installed for the modules that use autotools.
# patches/0001: the Meson build assumed a native build (GNU tool names by the
# target's system, tests that run xdt-csource, build-machine paths written
# into xfce-do-release). The man page xdt-csource.1 is now made with xsltproc
# and the DocBook stylesheets (docbook-xsl, in the build image) instead of
# being shipped in the tarball.
BUILDSYS=meson
# xdt-check-abi and xfce-build start with #!/bin/bash (the others with
# #!/usr/bin/env bash / python3 or #!/bin/sh): a QNX target's bash is the
# bash port's.
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install
  sed -i "1s|^#!/bin/bash|#!$PREFIX/bin/bash|" "$STAGE$PREFIX/bin/xdt-check-abi" "$STAGE$PREFIX/bin/xfce-build"
}
