# lief (Python): the Python binding of LIEF (import lief) -- parse, inspect,
# modify and write ELF, PE/COFF, Mach-O and Android formats. A nanobind
# extension module, lief/_lief.so, built by LIEF's own scikit-build-core
# backend (api/python/backend) from the same source tree, version and
# patches as ports/lief (the VERSION/GIT/REF line must be the one of
# ports/lief/recipe.sh), as python3-opencv does with opencv.
#
# The extension carries its own static copy of LIEF, as LIEF's published
# wheels do: the binding also links LIEF's private spdlog copy
# (lief_spdlog, a Python log sink), which libLIEF.so keeps hidden. So it
# needs no lief component at run time; it is built after it only to share
# the source tree.
VERSION=1.0.0; GIT=https://github.com/lief-project/LIEF.git; REF=1.0.0
SRCROOT="$SRC_DIR/lief"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  local p; for p in "$WS"/ports/lief/patches/*.patch; do
    [ -e "$p" ] || continue
    echo "-- patch (lief) $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
DEPS="python3 lief"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The backend's pinned build requirements (scikit-build-core, pydantic,
# tomli, ...): "python -m build --no-isolation" checks them.
do_configure() { qnx_py_venv -r "$S/api/python/build-requirements.txt"; }
# LIEF's backend replaces the config settings it is given with the ones of
# a TOML file (PYLIEF_CONF): the QNX toolchain, the target's Python headers
# and the build directory go there. The module is named _lief.so by LIEF
# itself (no SOABI suffix), so the build machine's suffix does not matter.
# The rules override puts the bundled mbedtls 4 / spdlog headers before the
# staged ones (ports/lief/files/qcc-isystem.cmake).
# nanobind_DIR: LIEF finds its bundled nanobind with find_package(PATHS
# <source>/cmake), which the toolchain's CMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY
# re-roots into the stage; a <Package>_DIR is taken as it is.
# FindPython needs no library for Development.Module, and the module must
# not link libpython (docs/porting-hazards.md 126).
do_build() {
  local conf="$B/lief-qnx.toml"
  mkdir -p "$B" && cat > "$conf" <<TOML || return 1
[lief.build]
type = "Release"
cache = false
ninja = true
parallel-jobs = 0
build-dir = "$B/build"
extra-cmake-opt = [
  "-DCMAKE_TOOLCHAIN_FILE=$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake",
  "-DCMAKE_POLICY_VERSION_MINIMUM=3.5",
  "-DCMAKE_USER_MAKE_RULES_OVERRIDE=$RECIPE_DIR/lief/files/qcc-isystem.cmake",
  "-DPython_EXECUTABLE=$B/venv/bin/python",
  "-DPython_INCLUDE_DIR=$STAGE$PREFIX/include/python$QNX_PYV",
  "-Dnanobind_DIR=$B/build/_deps/nanobind-src/cmake",
]

[lief.formats]
elf = true
pe = true
coff = true
macho = true
dex = true
art = true
oat = true
vdex = true

[lief.features]
json = true
frozen = true
runtime = false

[lief.logging]
enabled = true
debug = false
TOML
  PYLIEF_CONF="$conf" LIEF_VERSION_ENV="$VERSION" qnx_py_wheel "$S/api/python"
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/lief/_lief.so" >/dev/null
}
