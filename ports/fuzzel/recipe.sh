# fuzzel: an application launcher and dmenu replacement for wlroots
# compositors (labwc, sway): lists the installed .desktop applications with
# their icons, filters them as you type (fuzzy or exact matching) and starts
# the selected one; with --dmenu it reads the entries from stdin and prints
# the choice. Fonts through fcft, drawing with pixman. Needs wlr-layer-shell.
VERSION=1.15.1; GIT=https://codeberg.org/dnkl/fuzzel.git; REF=1.15.1
DEPS="pixman wayland wayland-protocols libxkbcommon fontconfig tllist fcft libpng linux-headers-input-codes"
# Keyboard layouts are compiled at start from xkeyboard-config's data.
RUNTIME_DEPS="xkeyboard-config"
BUILDSYS=meson
# - PNG icons with libpng, SVG icons with the bundled nanosvg (upstream's
#   defaults, named so that the build never depends on what is staged);
# - enable-cairo=disabled: cairo is only needed by the librsvg icon backend;
#   left on "auto" the build would link cairo whenever it happens to be staged;
# - the manual pages need scdoc on the build machine (patches/0002: without it
#   they are left out; --help, fuzzel.ini and the completions are installed
#   either way).
MESON_ARGS_EXTRA=( -Dpng-backend=libpng -Dsvg-backend=nanosvg -Dsystem-nanosvg=disabled
                   -Denable-cairo=disabled )
