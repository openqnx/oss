VERSION=3.0.12
# The release tarball: pkgconf's git tree needs autoreconf and the tarball
# ships a generated configure.  It also carries its own meson.build, which is
# the simpler path here (3.x deprecates the Autotools build; Meson is the
# supported one). 3.x: libpkgconf.so.8 (soversion set in meson.build, was .so.5
# in 2.3.0), and it also installs the bomtool, spdxtool and pccritic programs.
TARBALL=https://distfiles.ariadne.space/pkgconf/pkgconf-3.0.12.tar.xz
SHA256=0f97be8a3e716e5fb8b9269dc66585a5904a51e85086c160d37d4d5f7cd1c2df
BUILDSYS=meson
# A *target* pkg-config, for software built on the target itself.  The cross
# build on this machine uses hosttools/bin/pkg-config-native and never this
# binary -- so nothing in the workspace depends on it, and it is here because
# a QNX image that carries development headers wants one.
# 3.x dropped the "tests" option: its test programs are not built by default.
MESON_ARGS_EXTRA=( )
