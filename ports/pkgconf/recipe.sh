VERSION=3.0.11
# The release tarball: pkgconf's git tree needs autoreconf and the tarball
# ships a generated configure.  It also carries its own meson.build, which is
# the simpler path here (3.x deprecates the Autotools build; Meson is the
# supported one). 3.x: libpkgconf.so.8 (soversion set in meson.build, was .so.5
# in 2.3.0), and it also installs the bomtool, spdxtool and pccritic programs.
TARBALL=https://distfiles.ariadne.space/pkgconf/pkgconf-3.0.11.tar.xz
SHA256=d0cd841bc8e55b9da888106c00dc256d05b7d1d8e5a46f4be4eb4c5125bd2dc4
BUILDSYS=meson
# A *target* pkg-config, for software built on the target itself.  The cross
# build on this machine uses hosttools/bin/pkg-config-native and never this
# binary -- so nothing in the workspace depends on it, and it is here because
# a QNX image that carries development headers wants one.
# 3.x dropped the "tests" option: its test programs are not built by default.
MESON_ARGS_EXTRA=( )
