# libxkbcommon-x11: the X11 part of libxkbcommon -- the keymap and state of an
# X display's keyboard, read through the XKB extension (xkb_x11_*). fcitx5's
# X11 support needs it. ports/libxkbcommon builds without it, so that the
# Wayland stack does not depend on libxcb; this component adds just that one
# library, its header and its pkg-config file, from the same source.
# VERSION must be the version of ports/libxkbcommon: the X11 library fills
# libxkbcommon's internal keymap structure itself and hands it to
# libxkbcommon.so (do_install checks it). Update the two together.
VERSION=1.8.1; GIT=https://github.com/xkbcommon/libxkbcommon.git; REF=xkbcommon-1.8.1
DEPS="libxkbcommon libxcb"
BUILDSYS=meson
# As ports/libxkbcommon, with X11 on. No registry here (libxkbregistry belongs
# to ports/libxkbcommon and is the only part that needs libxml2); the data
# directories are given as there, although the X11 library itself reads none.
MESON_ARGS_EXTRA=( -Denable-docs=false -Denable-wayland=false -Denable-x11=true
                   -Denable-xkbregistry=false -Denable-tools=false -Denable-bash-completion=false
                   -Dxkb-config-root=/usr/local/share/X11/xkb -Dx-locale-root=/usr/local/share/X11/locale )
# The build makes libxkbcommon as well; only the X11 library is installed
# (libxkbcommon.so, its headers and xkbcommon.pc are ports/libxkbcommon's).
do_install() {
  local base t="$B/qnx-install"
  base=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/libxkbcommon/recipe.sh")
  [ "$base" = "$VERSION" ] || { echo "libxkbcommon-x11 $VERSION must be the version of ports/libxkbcommon ($base)"; return 1; }
  rm -rf "$t" && DESTDIR="$t" ninja -C "$B" install
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/include/xkbcommon"
  cp -a "$t$PREFIX"/lib/libxkbcommon-x11.* "$STAGE$PREFIX/lib/"
  install -m644 "$t$PREFIX/lib/pkgconfig/xkbcommon-x11.pc" "$STAGE$PREFIX/lib/pkgconfig/"
  install -m644 "$t$PREFIX/include/xkbcommon/xkbcommon-x11.h" "$STAGE$PREFIX/include/xkbcommon/"
}
