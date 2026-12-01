# wlr-randr: lists and sets the outputs of a wlroots compositor (mode, scale,
# position, transform, on/off) through wlr-output-management, the Wayland
# counterpart of xrandr.
VERSION=0.5.0; GIT=https://gitlab.freedesktop.org/emersion/wlr-randr.git; REF=v0.5.0
DEPS="wayland"
BUILDSYS=meson
MESON_ARGS_EXTRA=( )
