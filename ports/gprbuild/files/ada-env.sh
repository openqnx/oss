# ada-env.sh -- sourced by the recipes of the Ada components (gprbuild, xmlada, gnatcoll-*, ...).
#
# Three build-machine tools take part, all found under hosttools/:
#   gnat-qnx   the GNAT cross compiler (ports/gnat-cross; gnat-runtime unpacks it)
#   gprbuild   GPRbuild for this Linux machine, built once by the gprbuild component
#   GNAT 14 for this Linux machine: the distribution's (gnatmake-14, Debian/Ubuntu package
#              gnat-14) or a relocated copy of it in hosttools/gnat-host. Only gprbuild, the
#              Ada Web Server (its build runs Ada programs of its own) and gnat need it.
ADA_GCC_VERSION=14.3.0
ADA_CROSS="$WS/hosttools/gnat-qnx"
ADA_GPR="$WS/hosttools/gprbuild"
ADA_ADALIB="$ADA_CROSS/lib/gcc/$QNX_TRIPLE/$ADA_GCC_VERSION/adalib"

# the cross compiler (and, unless "$1" is nogpr, GPRbuild) first in PATH
ada_env() {
  [ -x "$ADA_CROSS/bin/$QNX_TRIPLE-gnatmake" ] || {
    echo "!! no GNAT cross compiler in hosttools/gnat-qnx: build gnat-runtime first (ports/gnat-cross)"; return 1; }
  export PATH="$ADA_CROSS/bin:$PATH"
  [ "$1" = nogpr ] && return 0
  [ -x "$ADA_GPR/bin/gprbuild" ] || {
    echo "!! no GPRbuild for the build machine in hosttools/gprbuild: build the gprbuild component first"; return 1; }
  export PATH="$ADA_GPR/bin:$PATH"
  # projects of the components in staging, before anything the build machine may have
  export GPR_PROJECT_PATH="$STAGE_SYSROOT$PREFIX/share/gpr"
  unset ADA_PROJECT_PATH ADA_INCLUDE_PATH ADA_OBJECTS_PATH
}

# ada_host_env <dir>: GNAT 14 of the build machine under its unversioned names, through links in <dir>
ada_host_env() {
  local d=$1 t h=""
  if [ -x "$WS/hosttools/gnat-host/usr/bin/gnatmake-14" ]; then h="$WS/hosttools/gnat-host/usr/bin"
  elif command -v gnatmake-14 >/dev/null; then h=$(dirname "$(command -v gnatmake-14)"); fi
  [ -n "$h" ] || { echo "!! no GNAT 14 for the build machine: install the package gnat-14 (apt install gnat-14)"; return 1; }
  if [ "${h#"$WS"}" != "$h" ]; then
    # the programs it builds need its shared run-time (the directory has nothing but libgnat, libgnarl)
    export PATH="$h:$PATH" LD_LIBRARY_PATH="${h%/bin}/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    return 0
  fi
  mkdir -p "$d"
  for t in gcc cpp gnat gnatmake gnatls gnatbind gnatlink gnatprep gnatchop gnatclean gnatkr gnatname; do
    [ -x "$h/$t-14" ] && ln -sfn "$h/$t-14" "$d/$t"
  done
  export PATH="$d:$PATH"
}

# Flags: no build paths in objects; staged libraries for the linker (also those needed
# indirectly). gprbuild itself gets -R: no run path into the toolchain or the staging tree.
ada_cflags() { echo "-O2 $QNX_PREFIX_MAP_FLAGS"; }
ada_ldflags() { echo "-L$STAGE_SYSROOT$PREFIX/lib -Wl,-rpath-link,$STAGE_SYSROOT$PREFIX/lib"; }

# Library projects: static, static-pic and relocatable (shared), each installed by gprinstall
# into the standard places: share/gpr/<name>.gpr (LIBRARY_TYPE selects the kind, default
# static), include/<name>/ (sources), lib/<name>.<kind>/ (library and .ali files).
ADA_KINDS="static static-pic relocatable"

# ada_lib_build <kind> <project.gpr> [gprbuild options...]   (after ada_env)
ada_lib_build() {
  local k=$1 p=$2; shift 2
  env -u CFLAGS -u CPPFLAGS -u LDFLAGS -u ADAFLAGS \
    gprbuild -p -m -R -j"$(nproc)" --target="$QNX_TRIPLE" -P"$p" -XLIBRARY_TYPE=$k -XXMLADA_BUILD=$k "$@" \
      -cargs $QNX_PREFIX_MAP_FLAGS -cargs:C -D_QNX_SOURCE "-I$STAGE_SYSROOT$PREFIX/include" \
      -largs $(ada_ldflags)
}
# ada_lib_install <kind> <project.gpr> [gprinstall options...]   (in do_install; after ada_env)
ada_lib_install() {
  local k=$1 p=$2; shift 2
  env -u CFLAGS -u CPPFLAGS -u LDFLAGS -u ADAFLAGS \
    gprinstall -p -f --no-manifest --target="$QNX_TRIPLE" --prefix="$STAGE$PREFIX" -P"$p" \
      -XLIBRARY_TYPE=$k -XXMLADA_BUILD=$k --build-name=$k --build-var=LIBRARY_TYPE "$@"
}
# gprinstall puts the shared library into lib/<name>.relocatable/ and a link to it into lib/.
# The run-time file belongs in lib/ (that is what the loader reads and what the run-time
# package holds); the project's directory gets the links instead.
ada_shlibs_to_libdir() {
  local L="$STAGE$PREFIX/lib" f n l
  for f in "$L"/*.relocatable/lib*.so*; do
    [ -f "$f" ] && [ ! -L "$f" ] || continue
    n=${f##*/}; rm -f "$L/$n"; mv "$f" "$L/$n" && ln -s "../$n" "$f" || return 1
    # the .so link for the linker, in both places
    l="${n%%.so*}.so"
    [ "$l" = "$n" ] || { ln -sfn "$n" "$L/$l"; ln -sfn "../$n" "${f%/*}/$l"; }
  done
}
# ada_check_installed: no build path in the installed project and library information files.
# GNAT records two in every .ali: the -ffile-prefix-map switches ("A" lines, only read by
# gprbuild -s for units it would compile again) and the directory of the configuration pragmas
# file (a "D" line; all other "D" lines have plain file names). The first are taken out, the
# second becomes /usr/src/<component>/...: still a name of its own for each library, because
# the binder compares files of the same name.
ada_check_installed() {
  local bad
  find "$STAGE$PREFIX" -name '*.ali' -type f -exec sed -i \
    -e "\\|^A .*$WS|d" -e "s|^D $WS/build/[^/]*/|D /usr/src/|" {} + || return 1
  bad=$(grep -rlF -e "$WS" -e "$ADA_CROSS" "$STAGE$PREFIX" --include='*.gpr' --include='*.ali' --include='*.cgpr') || true
  [ -z "$bad" ] || { echo "!! build paths in:"; echo "$bad"; return 1; }
}

# gpr_src_prepare: the edits gprbuild and libgpr make in their common source ($SRCROOT)
gpr_src_prepare() {
  # the sources carry a development placeholder; releases fill in version, year and kind (FSF GNAT)
  sed -i -e 's/"18\.0w"/"'$VERSION'"/' -e 's/"19940713"/"release"/' \
    -e 's/\(Current_Year : constant String := \)"2016"/\1"2025"/' \
    -e 's/\(Build_Type : constant Gnat_Build_Type := \)Gnatpro/\1FSF/' "$SRCROOT/gpr/src/gpr-version.ads" || return 1
  # GPR.Snames numbers its names by source line (GNAT.Source_Info.Line), and uses them where
  # Ada wants static values; the Line of GNAT 14 is not static. Write the numbers: the first
  # name after the line of N has First_Name_Id (2) + 1.
  python3 - "$SRCROOT/gpr/src/gpr-snames.ads" <<'EOP'
import re, sys
f = sys.argv[1]
out, first, n = [], None, 0
for i, line in enumerate(open(f).read().split("\n")):
    if re.match(r"\s*N\s*: constant Name_Id := Name_Id \(L\) - First_Name_Id;", line):
        first = i
        line = line.replace("Name_Id (L) - First_Name_Id", "0")
    elif "Name_Id (L) - N;" in line:
        line = line.replace("Name_Id (L) - N;", "%d;" % (i - first + 2))
        n += 1
    out.append(line)
if n < 100 or "Name_Id (L)" in "\n".join(out):
    sys.exit("gpr-snames.ads: not as expected")
open(f, "w").write("\n".join(out))
EOP
}
