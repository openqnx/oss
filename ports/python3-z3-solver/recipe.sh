# z3-solver (Python): the Python API of the Z3 theorem prover (import z3) --
# expressions, Solver/Optimize, quantifiers, bit-vectors, arrays,
# floating point, models -- a ctypes binding over libz3 from the z3
# component. Same source tree, version and patches as ports/z3 (the
# VERSION/GIT/REF line must be the one of ports/z3/recipe.sh), as
# python3-opencv does with opencv: fetched here only when it is not there.
#
# Nothing is compiled: z3core.py and z3consts.py are generated from the
# API headers by Z3's own scripts with the build machine's Python, the rest
# of the package is copied. The package loads libz3.so.5.5 by soname from
# the system's library directory (ports/z3/patches/0001 makes QNX take the
# versioned name; the PyPI wheel would carry a copy of libz3 instead).
VERSION=5.5.0; GIT=https://github.com/Z3Prover/z3.git; REF=z3-5.5.0
SRCROOT="$SRC_DIR/z3"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  local p; for p in "$WS"/ports/z3/patches/*.patch; do
    echo "-- patch (z3) $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
DEPS="python3 z3"
# The package loads libz3.so.5.5 with ctypes: no DT_NEEDED shows it.
RUNTIME_DEPS="python3 z3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV
Z3_SOVERSION=5.5
Z3_PY_VERSION=5.5.0.0
Z3_API_HEADERS="z3_api.h z3_ast_containers.h z3_algebraic.h z3_polynomial.h z3_rcf.h z3_fixedpoint.h z3_optimization.h z3_fpa.h z3_spacer.h"
do_configure() {
  local sv
  sv=$(cat "$S/scripts/VERSION.txt") || return 1
  [ "$sv" = "$Z3_PY_VERSION" ] || { echo "the z3 tree is $sv, this recipe $Z3_PY_VERSION: update ports/z3 and this recipe together"; return 1; }
}
# The same two generator commands src/api/python/CMakeLists.txt runs.
# -E -s, not -I: the generators import their helper module
# (mk_genfile_common) from scripts/, the script's own directory, which -I
# leaves out of sys.path.
do_build() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" h hs=()
  for h in $Z3_API_HEADERS; do hs+=( "$S/src/api/$h" ); done
  rm -rf "$B/py" && mkdir -p "$B/py/z3" || return 1
  "$hostpy" -E -s "$S/scripts/update_api.py" "${hs[@]}" --z3py-output-dir "$B/py" --z3py-soversion "$Z3_SOVERSION" || return 1
  "$hostpy" -E -s "$S/scripts/mk_consts_files.py" "${hs[@]}" --z3py-output-dir "$B/py" || return 1
  cp "$S"/src/api/python/z3/*.py "$B/py/z3/" || return 1
  grep -q "^_sover = '$Z3_SOVERSION'" "$B/py/z3/z3core.py" || { echo "z3core.py does not name libz3.so.$Z3_SOVERSION"; return 1; }
}
# The package and a minimal dist-info, so that importlib.metadata and pip
# see z3-solver as installed (the name and version of the PyPI release).
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" di
  di="$sp/z3_solver-$Z3_PY_VERSION.dist-info"
  rm -rf "$sp/z3" "$di" && mkdir -p "$sp/z3" "$di" || return 1
  cp "$B"/py/z3/*.py "$sp/z3/" || return 1
  printf 'Metadata-Version: 2.1\nName: z3-solver\nVersion: %s\nSummary: an efficient SMT solver library\nLicense: MIT\n' "$Z3_PY_VERSION" > "$di/METADATA"
  echo "qnxbuild" > "$di/INSTALLER"
  printf 'z3\n' > "$di/top_level.txt"
}
