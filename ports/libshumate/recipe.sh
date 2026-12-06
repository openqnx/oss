# libshumate: GTK 4 map widget (tiles, markers, vector maps) from GNOME. Ported by request; see ports/libshumate/README.md.
# No GObject introspection, Vala bindings or API docs (host tools the cross build lacks); no sysprof.
VERSION=1.7.1; GIT=https://gitlab.gnome.org/GNOME/libshumate.git; REF=1.7.1
# GTK 4 (the widget) with cairo and glib; libsoup (tile downloads), SQLite
# (the tile cache), json-glib and protobuf-c (vector tiles and styles).
DEPS="glib cairo sqlite gtk4 libsoup json-glib protobuf-c"
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dgir=false -Dvapi=false -Dgtk_doc=false -Ddemos=false -Dsysprof=disabled )
