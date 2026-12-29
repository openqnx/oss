# libgpr: the GNAT project file library of GPRbuild ("with "gpr";"), which programs use to
# read .gpr files (GNATcoll projects, gnatinspect). Same source release as gprbuild.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (all files in
# gpr/src): programs that link it keep their own license.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gprbuild.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada"
. "$WS/ports/gprbuild/files/ada-env.sh"
do_patch() {
  gpr_src_prepare || return 1
  # The library file is libgnatprj, not libgpr: gRPC installs a libgpr.so of its own (Debian uses
  # the same name for the same reason). Projects say "with "gpr";" as everywhere else. Upstream
  # gives the shared library no version: without one every release has the same soname.
  sed -i 's/^   for Library_Name use "gpr";/   for Library_Name use "gnatprj";\n   for Library_Version use "libgnatprj.so.'$VERSION'";/' "$SRCROOT/gpr/gpr.gpr"
  grep -q 'libgnatprj.so.'$VERSION "$SRCROOT/gpr/gpr.gpr"
}
do_configure() { rm -rf "$B" && cp -a "$S/gpr" "$B"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k; for k in $ADA_KINDS; do ada_lib_build $k gpr.gpr -XBUILD=production || return 1; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k; for k in $ADA_KINDS; do
    ada_lib_install $k gpr.gpr -XBUILD=production --build-var=GPR_BUILD --install-name=gpr || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/libgpr" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
