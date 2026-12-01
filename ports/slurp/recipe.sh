# slurp: lets the user pick a region or an output of a Wayland compositor
# with the pointer and prints its geometry, typically for grim
# ("grim -g "$(slurp)""). Needs wlr-layer-shell.
VERSION=1.5.0; GIT=https://github.com/emersion/slurp.git; REF=v1.5.0
DEPS="wayland wayland-protocols cairo libxkbcommon"
RUNTIME_DEPS="xkeyboard-config"
BUILDSYS=meson
# No man page (scdoc is not a build tool here).
MESON_ARGS_EXTRA=( -Dman-pages=disabled )
