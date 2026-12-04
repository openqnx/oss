# oss-desktop: the whole desktop with one command, "apk add oss-desktop" (until
# 1.0 this meta package was qnx-desktop, and oss-desktop was the session alone:
# that is oss-desktop-core now) --
# a session like Raspberry Pi OS' on QNX Screen, from the ported components.
# Like rpd-wayland-all there, it is only the sum of the groups below, each a
# meta package of its own that can be installed alone (a board short of space
# takes oss-desktop-core and oss-desktop-theme: the session and its look):
#   oss-desktop-core          the session: labwc, Xfce panel/session/settings,
#                             Thunar, terminal, D-Bus; the boot entry
#                             oss-desktop-start
#   oss-desktop-theme         icon themes, fonts (CJK, emoji)
#   oss-desktop-preferences   printing, service discovery, time
#   oss-desktop-utilities     editor, image viewer, calculator, archives
#   oss-desktop-applications  web browser, media players
#   oss-desktop-developer     compiler, CMake, Python, Git, GDB, Node.js
#   oss-desktop-graphics      GStreamer plugin sets, FFmpeg, Mesa
#   oss-desktop-extras        desktop in a browser, VNC viewer, SSH, sudo
#   oss-desktop-flutter       Flutter engine, Wayland embedder, sample applications
# What QNX itself must provide (Screen with the board's graphics support,
# input, network, a writable /data) is not a package: the board image carries it.
#
# To add when written (not in ports/ yet):
#   oss-desktop-pi            board tools: vcgencmd/pinctrl counterparts, a
#                             configuration tool, panel temperature/voltage
VERSION=2.0
DEPS="oss-desktop-core oss-desktop-theme oss-desktop-preferences oss-desktop-utilities oss-desktop-applications oss-desktop-developer oss-desktop-graphics oss-desktop-extras oss-desktop-flutter"
RUNTIME_DEPS="oss-desktop-core oss-desktop-theme oss-desktop-preferences oss-desktop-utilities oss-desktop-applications oss-desktop-developer oss-desktop-graphics oss-desktop-extras oss-desktop-flutter"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/oss-desktop/files/." "$SRCROOT/"; }
do_build() { :; }
# The package must hold a file to exist (qnxpkg writes no package for an empty
# file list): the member list, share/oss-desktop/oss-desktop.list -- the header
# from files/ and one member per line, written from RUNTIME_DEPS so that the
# list on the target is what the package depends on.
do_install() {
  install -d "$STAGE$PREFIX/share/oss-desktop"
  { cat "$S/share/oss-desktop/oss-desktop.list.in"; printf '%s\n' $RUNTIME_DEPS; } > "$STAGE$PREFIX/share/oss-desktop/oss-desktop.list"
  chmod 644 "$STAGE$PREFIX/share/oss-desktop/oss-desktop.list"
}
