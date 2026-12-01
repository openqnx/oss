# kanshi: applies output profiles in a wlroots compositor (labwc, sway): the
# configuration lists sets of monitors with mode, position, scale and
# transform, and kanshi switches to the matching profile whenever outputs are
# plugged or unplugged (wlr-output-management). The Wayland counterpart of
# autorandr.
VERSION=1.9.0; GIT=https://gitlab.freedesktop.org/emersion/kanshi.git; REF=v1.9.0
DEPS="wayland libscfg"
BUILDSYS=meson
# - ipc=disabled: kanshictl talks to the daemon over Varlink, and libvarlink
#   is not ported; profiles are still switched automatically and reloaded on
#   SIGHUP;
# - no man pages (scdoc is not a build tool here).
MESON_ARGS_EXTRA=( -Dipc=disabled -Dman-pages=disabled )
