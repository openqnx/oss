# grim: takes screenshots of a Wayland compositor (wlr-screencopy or
# ext-image-copy-capture): the whole layout, one output or a region
# ("grim -g "$(slurp)" shot.png"). Writes PNG, JPEG or PPM.
VERSION=1.5.0; GIT=https://gitlab.freedesktop.org/emersion/grim.git; REF=v1.5.0
DEPS="wayland wayland-protocols pixman libpng libjpeg-turbo"
BUILDSYS=meson
# No man page (scdoc is not a build tool here); the shell completions are data.
MESON_ARGS_EXTRA=( -Djpeg=enabled -Dman-pages=disabled )
