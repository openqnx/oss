# gspell: spell checking for GTK 3 applications -- a GspellChecker on top of
# Enchant, inline checking of a GtkTextView/GtkEntry (red underlines, the
# suggestions in the context menu), a "check spelling" dialog and language
# chooser; language names come from ICU. Mousepad's spell check plugin uses
# it. The words come from Enchant's providers (here aspell): with the aspell-en
# dictionary, English (en_US, en_GB, en_CA, en_AU) is checked.
VERSION=1.14.6
TARBALL=https://download.gnome.org/sources/gspell/1.14/gspell-1.14.6.tar.xz
SHA256=d02a6f1ff3cf324798f184062a6777302ef4b325deab277d8469d3816c69282d
DEPS="glib gtk3 enchant icu"
# A dictionary: without one every language list is empty.
RUNTIME_DEPS="enchant aspell-en"
BUILDSYS=meson
# - no GObject introspection data and no Vala bindings (no g-ir-scanner or
#   vapigen that can run for the target); no gtk-doc reference;
# - no unit tests (they need a display at build time), so none installed;
# - gspell-app (a small window to try the checker) is built: it is how a
#   user sees the dictionaries work.
MESON_ARGS_EXTRA=( -Dgobject_introspection=false -Dvapi=false -Dgtk_doc=false
                   -Dtests=false -Dinstall_tests=false -Dgspell_app=true )
