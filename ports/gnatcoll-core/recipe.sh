# gnatcoll-core: the GNAT Components Collection, core packages: GNATCOLL.JSON, VFS, Traces,
# Mmap, Email, Config, Templates, Strings, Hash (BLAKE3, xxHash), OS.Process, Promises, ...
# (gnatcoll_minimal, gnatcoll_core) and GNATCOLL.Projects, which reads GPRbuild project files
# (gnatcoll_projects, uses libgpr). "with "gnatcoll";" names all of them.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1. Every library source
# with a license header has the exception, and COPYING.RUNTIME comes with the release:
# programs that link it keep their own license. The BLAKE3 C code is CC0-1.0 or Apache-2.0,
# xxHash is BSD-2-Clause.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gnatcoll-core.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr"
. "$WS/ports/gprbuild/files/ada-env.sh"
_PARTS="minimal core projects"
do_patch() {
  # what upstream's gnatcoll_*.gpr.py write as the defaults before a build
  sed -i -e 's/_VERSION_DEFAULT\( *\):= "[0-9.]*"/_VERSION_DEFAULT\1:= "'$VERSION'"/' "$SRCROOT"/*/config/*_constants.gpr
}
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1
  # core includes minimal, and projects core, by name: from the tree being built
  export GPR_PROJECT_PATH="$B/minimal:$B/core:$B/projects:$GPR_PROJECT_PATH"
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr || return 1; done; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$B/minimal:$B/core:$B/projects:$GPR_PROJECT_PATH"
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr --install-name=gnatcoll_$p || return 1; done; done
  # the project that names all of them ("with "gnatcoll";"), which the bindings use
  install -m644 "$S/gnatcoll.gpr" "$STAGE$PREFIX/share/gpr/gnatcoll.gpr"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-core" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
