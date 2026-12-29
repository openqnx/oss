# xdg-desktop-portal-gtk: the GTK 3 backend of xdg-desktop-portal. It draws
# what the portal service only describes: the file chooser, the "open
# with" dialog, the print dialog, notifications, the account and e-mail
# dialogs, and it answers the Settings portal (colour scheme, fonts,
# high-contrast) from GSettings. xdg-desktop-portal starts it over D-Bus
# (org.freedesktop.impl.portal.desktop.gtk) when a portal call needs it.
VERSION=1.15.3; GIT=https://github.com/flatpak/xdg-desktop-portal-gtk.git; REF=1.15.3
BUILDSYS=meson
# xdg-desktop-portal: the interface descriptions the backend is generated
# from (and the service that calls it). gtk3: the dialogs.
# gsettings-desktop-schemas, fontconfig: the Settings portal.
DEPS="xdg-desktop-portal glib gtk3 gsettings-desktop-schemas fontconfig dbus gettext"
RUNTIME_DEPS="xdg-desktop-portal gsettings-desktop-schemas"
# wallpaper: needs gnome-desktop-3.0 (the GNOME background code), which is
# not ported.
MESON_ARGS_EXTRA=( -Dwallpaper=disabled -Dsettings=enabled
                   -Dappchooser=enabled -Dlockdown=enabled )
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install
  # gtk.portal says "UseIn=gnome"; on any other desktop xdg-desktop-portal
  # asks portals.conf which backend to use. This is the only backend here,
  # so it is the default for every desktop (a desktop's own
  # <name>-portals.conf, or the user's, comes first).
  local d="$STAGE$PREFIX/share/xdg-desktop-portal"
  mkdir -p "$d"
  printf '%s\n' '[preferred]' 'default=gtk' > "$d/portals.conf"
}
