VERSION=2026.1.2; GIT=https://github.com/openvinotoolkit/openvino.git; REF=2026.1.2
# The openvino Python package (import openvino: Core, Model, the op sets,
# the readers' Python modules) for the ported python3 and numpy -- as a
# component of its own, so that the openvino component (the C++ runtime,
# CPU plugin and readers) does not come to depend on python3 and numpy.
#
# OpenVINO builds its Python modules inside its own tree (alone, they need
# the build directory of a full OpenVINO build, its "developer package").
# So this recipe configures the openvino component's tree with that
# component's CMake arguments -- taken from its recipe (_ov_args), not
# copied -- plus the Python options, builds only the Python modules (the
# libraries they link are compiled again in this build directory and stay
# there; the CPU plugin is not built) and installs only the Python package.
# _pyopenvino and the py_*_frontend modules then need libopenvino.so.2612
# and the readers by soname, which the openvino component provides.
#
# Same tree and patches as the openvino component (the VERSION/GIT/REF line
# above must be that of ports/openvino/recipe.sh). Fetched here only when it
# is not there yet.
SRCROOT="$SRC_DIR/openvino"
do_fetch() {
  git clone -q --recurse-submodules --shallow-submodules --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  local p; for p in "$WS"/ports/openvino/patches/*.patch; do
    echo "-- patch (openvino) $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
DEPS="openvino python3 numpy pybind11"
# openvino's Python package imports numpy when it is loaded; libopenvino and
# libpython are found from the modules' DT_NEEDED.
RUNTIME_DEPS="python3 numpy"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV
do_configure() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" ov
  mapfile -t ov < <( source "$WS/ports/openvino/recipe.sh" >/dev/null 2>&1
                     printf '%s\n' "$VERSION"; _ov_args && printf '%s\n' "${OV_ARGS[@]}" )
  [ "${ov[0]}" = "$VERSION" ] || { echo "ports/openvino builds ${ov[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ "${#ov[@]}" -gt 10 ] || { echo "no CMake arguments from ports/openvino"; return 1; }
  local py=(
    -DENABLE_PYTHON=ON -DENABLE_WHEEL=OFF
    # The build machine's Python 3.14 (hosttools) runs at build time and
    # decides the install directory (lib/python3.14/site-packages); the
    # headers, library and extension suffix are the target's (the build
    # machine's suffix would be cpython-314-x86_64-linux-gnu).
    -DPython3_EXECUTABLE="$hostpy"
    -DPython3_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPython3_LIBRARY="$STAGE$PREFIX/lib/libpython$QNX_PYV.so"
    -DPython3_SOABI=cpython-${QNX_PYV/./}
    -DPYTHON_MODULE_EXTENSION=.cpython-${QNX_PYV/./}.so )
  # openvino's arguments first: a later -D wins.
  cmake -S "$S" -B "$B" -G Ninja "${ov[@]:1}" "${py[@]}"
}
do_build() { cmake --build "$B" -j"$(nproc)" --target pyopenvino py_ov_frontends openvino_jax_frontend; }
# Only the Python package's install component: everything else this build
# could install is the openvino component's.
# Plus the JAX reader (libopenvino_jax_frontend.so.2612), which OpenVINO
# installs only for Python (its "jax" component; the openvino component does
# not have it) and openvino.frontend.jax loads.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" --component "pyopenvino_python$QNX_PYV" || return 1
  DESTDIR="$STAGE" cmake --install "$B" --component jax || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/openvino"/_pyopenvino*.so >/dev/null
}
