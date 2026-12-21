# zenity: dialog boxes for shell scripts (GTK 4, libadwaita) -- messages,
# questions, text entry and passwords, lists, forms, calendars, scales,
# progress bars fed from standard input, file and colour choosers. A script
# reads the answer from zenity's output and exit status (0 OK, 1 Cancel,
# 5 timeout). Release series 4.2 (GNOME 48/49), the latest stable one.
VERSION=4.2.2
TARBALL=https://download.gnome.org/sources/zenity/4.2/zenity-4.2.2.tar.xz
SHA256=019186a996096ef4fc356e21577b5673f5baa3a29ac8e3d608b753371c18018d
# libadwaita >= 1.2 (AdwApplication, the message dialogs); the libadwaita
# component is 1.6 on GTK 4.16.
DEPS="glib gtk4 libadwaita"
# A font for the dialog text; the dialogs' themed icons.
RUNTIME_DEPS="gtk4 libadwaita font-dejavu"
BUILDSYS=meson
# - webkitgtk=false: --text-info --html needs WebKitGTK 6, which is not ported
#   (plain-text --text-info works);
# - manpage=false: the man page is made by running the zenity just built
#   through help2man, which a cross build cannot do (upstream skips it when
#   cross building anyway; this only says so). --help is built in as usual.
MESON_ARGS_EXTRA=( -Dwebkitgtk=false -Dmanpage=false )
