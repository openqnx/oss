# gprbuild: GPRbuild, the project-file build tool for Ada and mixed-language programs
# (gprbuild, gprconfig, gprclean, gprinstall, gprls, gprname), running on QNX.
# On the target it drives the compiler of the gnat component (Ada, C) and the assembler and
# linker of binutils.
#
# License: the programs are GPL-3.0-or-later (no run-time exception). They are tools; what
# they build is not affected. The library part is a component of its own (libgpr).
#
# The same source is built twice: first for the build machine, into hosttools/gprbuild --
# every other Ada component is built with that one -- and then for the target. Both use
# upstream's bootstrap.sh (gnatmake only; the XML/Ada sources are compiled in), because
# GPRbuild and XML/Ada need each other.
# The build machine needs GNAT 14 for the first step (package gnat-14, see files/ada-env.sh).
VERSION=26.0.0
BUILDSYS=custom
DEPS="gnat-runtime"
GPR_COMMIT=bdfb879cf03643ec8e48a09ce07b08c4a6ff0263     # gprbuild v26.0.0
KB_COMMIT=72c8aca4324a736a434d985ba1d02f5665e33355      # gprconfig_kb v26.0.0
XMLADA_COMMIT=5e5b761eb827f458efd2043a5e9ab03e1a614720  # xmlada v26.0.0
. "$WS/ports/gprbuild/files/ada-env.sh"
_clone() { # <url> <commit> <dir>
  git init -q "$3" && git -C "$3" remote add origin "$1" \
    && git -C "$3" fetch -q --depth 1 origin "$2" \
    && git -C "$3" -c advice.detachedHead=false checkout -q FETCH_HEAD || { rm -rf "$SRCROOT"; return 1; }
}
do_fetch() {
  _clone https://github.com/AdaCore/gprbuild.git $GPR_COMMIT "$SRCROOT" \
    && _clone https://github.com/AdaCore/gprconfig_kb.git $KB_COMMIT "$SRCROOT/kb" \
    && _clone https://github.com/AdaCore/xmlada.git $XMLADA_COMMIT "$SRCROOT/xmlada"
}
do_patch() { gpr_src_prepare; }
# _bootstrap <dir> <options of bootstrap.sh>: in a copy, it writes into the source tree
_bootstrap() {
  local d=$1; shift
  ( cd "$d" && sh ./bootstrap.sh --with-xmlada="$d/xmlada" --with-kb="$d/kb" "$@" )
}
do_build() {
  local key="$VERSION $(cat "$WS/ports/gprbuild/patches/"*.patch "$WS/ports/gprbuild/recipe.sh" | sha256sum | cut -c1-16)"
  rm -rf "$B/host" "$B/target" && cp -a "$S" "$B/target" || return 1
  if [ "$(cat "$ADA_GPR/.version" 2>/dev/null)" != "$key" ]; then
    echo "-- GPRbuild for the build machine -> hosttools/gprbuild"
    cp -a "$S" "$B/host" || return 1
    ( ada_host_env "$B/hostbin" || exit 1
      export CC=gcc GNATMAKE=gnatmake CFLAGS="-O2" GNATMAKEFLAGS="-j$(nproc) -bargs -static -largs -static-libgcc -s"
      _bootstrap "$B/host" --prefix="$B/hostinst" ) || return 1
    "$B/hostinst/bin/gprbuild" --version || return 1
    echo "$key" > "$B/hostinst/.version"
    rm -rf "$ADA_GPR.new" && cp -a "$B/hostinst" "$ADA_GPR.new" && rm -rf "$ADA_GPR" && mv "$ADA_GPR.new" "$ADA_GPR" || return 1
  fi
  # static Ada run-time, as upstream builds its tools (-R: no RPATH into the toolchain)
  ( ada_env nogpr || exit 1
    export CC=$QNX_TRIPLE-gcc GNATMAKE="$QNX_TRIPLE-gnatmake -R" CFLAGS="$(ada_cflags)" \
      GNATMAKEFLAGS="-j$(nproc) -bargs -static -Es -largs -static-libgcc -s"
    _bootstrap "$B/target" --prefix="$PREFIX" --build )
}
do_install() {
  DESTDIR="$STAGE" _bootstrap "$B/target" --prefix="$PREFIX" --install || return 1
  # what gprbuild and gprconfig take as the default target
  echo "$QNX_TRIPLE" > "$STAGE$PREFIX/share/gprconfig/default_target"
  install -Dm644 "$S/COPYING3" "$STAGE$PREFIX/share/doc/gprbuild/COPYING3"
  install -m644 "$S/COPYING.RUNTIME" "$STAGE$PREFIX/share/doc/gprbuild/COPYING.RUNTIME"
}
