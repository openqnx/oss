# oss-desktop-flutter: Flutter applications in the desktop session -- the
# Flutter engine, the Wayland embedder that runs a Flutter bundle as a client
# of the session's compositor (qnx-flutter-wayland), and two applications built
# with them (a counter, an HMI demonstration) that appear in the menu.
# This component holds no program of its own: it is a meta package. Installing
# it installs the components below (DEPS builds them first, RUNTIME_DEPS is
# what the package depends on; keep the two lines the same).
VERSION=2.0
DEPS="flutter-engine qnx-flutter-wayland flutter-counter-example flutter-hmi-demo"
RUNTIME_DEPS="flutter-engine qnx-flutter-wayland flutter-counter-example flutter-hmi-demo"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/oss-desktop-flutter/files/." "$SRCROOT/"; }
do_build() { :; }
# The package must hold a file to exist (qnxpkg writes no package for an empty
# file list): the member list, share/oss-desktop/flutter.list -- the header
# from files/ and one member per line, written from RUNTIME_DEPS so that the
# list on the target is what the package depends on.
do_install() {
  install -d "$STAGE$PREFIX/share/oss-desktop"
  { cat "$S/share/oss-desktop/flutter.list.in"; printf '%s\n' $RUNTIME_DEPS; } > "$STAGE$PREFIX/share/oss-desktop/flutter.list"
  chmod 644 "$STAGE$PREFIX/share/oss-desktop/flutter.list"
}
