# xdg-desktop-portal: the D-Bus service (org.freedesktop.portal.Desktop)
# through which applications ask the desktop for a file chooser, to open a
# URI, for the desktop settings (colour scheme, fonts), notifications,
# printing, screenshots and more; GTK, Qt and libportal use it when it is
# on the session bus. It does not draw anything itself: a backend such as
# xdg-desktop-portal-gtk provides the dialogs. Installed with it:
# xdg-permission-store (which app may do what) and the D-Bus interface
# descriptions that backends are built from.
#
# QNX build: without the document portal (a FUSE file system), the
# PipeWire portals (camera, screen-cast, remote-desktop, clipboard), the
# trash, game-mode and realtime portals; every caller is a host app (there
# are no Flatpak or Snap sandboxes). See patches/.
VERSION=1.22.2; GIT=https://github.com/flatpak/xdg-desktop-portal.git; REF=1.22.2
BUILDSYS=meson
# json-glib: permission and notification data. gdk-pixbuf: the icon
# validator. gstreamer, gst-plugins-base (pbutils): the sound validator.
# dbus: the session bus that starts the services. gettext: translations.
DEPS="glib json-glib gdk-pixbuf gstreamer gst-plugins-base dbus gettext"
RUNTIME_DEPS="dbus"
# The two Meson subprojects (gvdb for the permission store, and libglnx,
# which the QNX build does not use) come from the commits pinned in
# subprojects/*.wrap.
# bubblewrap (the sandbox the validators can run in) does not exist on QNX:
# both validators run unsandboxed, as upstream's options allow.
# geoclue, gudev, systemd: not ported. tests: need pytest, dbusmock, umockdev.
MESON_ARGS_EXTRA=( -Dgeoclue=disabled -Dgudev=disabled -Dsystemd=disabled
                   -Dflatpak-interfaces=disabled
                   -Dsandboxed-image-validation=disabled
                   -Dsandboxed-sound-validation=disabled
                   -Dtests=disabled -Dinstalled-tests=false
                   -Ddocumentation=disabled -Dman-pages=disabled )
