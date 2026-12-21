# webp-pixbuf-loader: the gdk-pixbuf loader module for WebP -- every GdkPixbuf
# program (GTK image views and icons, Thunar and Ristretto thumbnails, the
# desktop background, swaylock -i) reads WebP stills and animations, and
# gdk_pixbuf_save(..., "webp") writes them (quality, lossless, ICC profile).
# Also installs share/thumbnailers/webp-pixbuf.thumbnailer (thumbnails through
# gdk-pixbuf-thumbnailer).
VERSION=0.2.7; GIT=https://github.com/aruiz/webp-pixbuf-loader.git; REF=0.2.7
DEPS="glib gdk-pixbuf libwebp"
# gdk-pixbuf: its apk trigger (APK_TRIGGERS of ports/gdk-pixbuf) adds the module
# to loaders.cache when this package is installed or removed.
RUNTIME_DEPS="gdk-pixbuf"
BUILDSYS=meson
# - the module directory on the target is given, not read from
#   gdk-pixbuf-2.0.pc through the cross pkg-config (which can put the staging
#   tree in front of a path variable);
# - the build writes no loaders.cache (the target's is written by the trigger);
#   upstream's unit tests (t1..t_signals) are built but not installed.
MESON_ARGS_EXTRA=( -Dgdk_pixbuf_moduledir="$PREFIX/lib/gdk-pixbuf-2.0/2.10.0/loaders" )
