# gnatcoll-bindings: GNATcoll packages over C libraries: GNATCOLL.GMP, Iconv, Python (3.14),
# Readline, Traces.Syslog, Coders.ZLib, Coders.LZMA, Coders.ZSTD. One project each:
# with "gnatcoll_gmp"; "gnatcoll_iconv"; "gnatcoll_python"; "gnatcoll_readline";
# "gnatcoll_syslog"; "gnatcoll_zlib"; "gnatcoll_lzma"; "gnatcoll_zstd".
#
# License: the Ada sources are GPL-3.0-or-later with the GCC Runtime Library Exception 3.1
# (the C part of gnatcoll_gmp: GPL-2.0-or-later header, the release's COPYING.RUNTIME). The C
# libraries keep their own terms: GNU Readline is GPL-3.0-or-later without an exception, so a
# program that links gnatcoll_readline is under the GPL; GMP and libiconv are LGPL.
#
# Not built: cpp (GNATCOLL.CPP.Strings maps libstdc++'s std::string; QNX has libc++, and the
# GNAT cross toolchain has no C++ compiler) and omp (GCC's libgomp, not built for QNX).
VERSION=26.0.0; GIT=https://github.com/AdaCore/gnatcoll-bindings.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr gnatcoll-core gmp libiconv python3 readline ncurses zlib xz zstd"
. "$WS/ports/gprbuild/files/ada-env.sh"
_PARTS="gmp iconv python readline syslog zlib lzma zstd"
do_patch() {
  sed -i 's/_VERSION_DEFAULT\( *\):= "[0-9.]*"/_VERSION_DEFAULT\1:= "'$VERSION'"/' "$SRCROOT/zstd/config/"*.gpr
  # GNATCOLL.ZSTD.Controlled uses GNATCOLL.OS, which is in gnatcoll_core, not in gnatcoll_minimal
  sed -i 's/^with "gnatcoll_minimal";/with "gnatcoll_core";/' "$SRCROOT/zstd/gnatcoll_zstd.gpr"
  grep -q '^with "gnatcoll_core"' "$SRCROOT/zstd/gnatcoll_zstd.gpr"
}
do_configure() { rm -rf "$B" && cp -a "$S" "$B" && rm -rf "$B/python" && mv "$B/python3" "$B/python"; }
# what the setup.py of each binding passes. The Python include directory is given to the
# compiler only (below): the projects would write it into the installed files.
_OPTS=( -XGNATCOLL_VERSION=$VERSION -XGNATCOLL_ICONV_OPT=-liconv
        -XGNATCOLL_PYTHON_LIBS=-lpython3.14 -XGNATCOLL_LIBPYTHON_KIND=shared )
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" \
      -cargs:C "-I$STAGE_SYSROOT$PREFIX/include/python3.14" || return 1; done; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" --install-name=gnatcoll_$p \
      --sources-subdir=include/gnatcoll_$p || return 1; done; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-bindings" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
