# wl-clipboard: wl-copy and wl-paste, the command-line clipboard tools of
# Wayland sessions (labwc and other wlroots compositors): wl-copy takes text
# or a file from stdin, wl-paste prints the selection, also the primary one.
# Uses wlr-data-control when the compositor has it, so no window is needed.
VERSION=2.3.0; GIT=https://github.com/bugaevc/wl-clipboard.git; REF=v2.3.0
DEPS="wayland wayland-protocols"
BUILDSYS=meson
MESON_ARGS_EXTRA=( )
