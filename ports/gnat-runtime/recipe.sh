# gnat-runtime: the shared GNAT Ada run-time, libgnat-14.so and libgnarl-14.so (tasking),
# for Ada programs built with the gnat-cross toolchain and "gnatmake -R ... -bargs -shared".
# The libraries are taken from that toolchain (built together with it from the same patched
# GCC 14.3.0, see ports/gnat-cross), not built again here.
# libgcc_s.so.1 is not in this package: QNX ships that soname in /lib, and the run-time
# links against QNX's (the toolchain's own libgcc_s, built without symbol versions as
# QNX's is, is removed from the toolchain).
# The toolchain is hosttools/gnat-qnx; when it is not there, the build unpacks the
# gnat-cross release file (GNAT_TARBALL, checked against GNAT_SHA256) from dist/ and
# points it at this SDP with its setup.sh.
VERSION=14.3.0
BUILDSYS=custom
GNAT_TARBALL=gnat-qnx-14.3.0-r2-linux-x86_64.tar.xz
GNAT_SHA256=e15c2b74e11ac0cb5e51a232ba5d27446b5f6104e17511ad1a836b6ed5e78acd
_gnat_adalib() {
  echo "$WS/hosttools/gnat-qnx/lib/gcc/$QNX_TRIPLE/$VERSION/adalib"
}
_gnat_toolchain() {
  local H="$WS/hosttools" t="$WS/dist/$GNAT_TARBALL"
  if [ ! -x "$H/gnat-qnx/bin/$QNX_TRIPLE-gnatmake" ]; then
    [ -f "$t" ] || { echo "!! no GNAT cross toolchain: hosttools/gnat-qnx, or dist/$GNAT_TARBALL (ports/gnat-cross)"; return 1; }
    echo "$GNAT_SHA256  $t" | sha256sum -c --quiet || { echo "!! $GNAT_TARBALL: wrong SHA-256"; return 1; }
    mkdir -p "$H" && rm -rf "$H/gnat-qnx" && tar xJf "$t" -C "$H" || return 1
  fi
  # the binutils links and sysroots must name this machine's SDP
  "$H/gnat-qnx/setup.sh" "$QNX_SDP_ROOT" >/dev/null
}
do_fetch() {
  _gnat_toolchain || return 1
  [ -f "$(_gnat_adalib)/libgnat-14.so" ] || { echo "!! no libgnat-14.so in $(_gnat_adalib)"; return 1; }
  # no source of its own: a note of where the libraries come from (an empty tree is a failed fetch)
  mkdir -p "$SRCROOT" && echo "libgnat-14.so, libgnarl-14.so from the gnat-cross toolchain $VERSION" > "$SRCROOT/SOURCE"
}
do_build() { _gnat_toolchain; }
do_install() {
  local L; L=$(_gnat_adalib)
  install -Dm755 "$L/libgnat-14.so" "$STAGE$PREFIX/lib/libgnat-14.so" || return 1
  install -Dm755 "$L/libgnarl-14.so" "$STAGE$PREFIX/lib/libgnarl-14.so" || return 1
}
