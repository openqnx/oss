# gcr4: GNOME's certificate and key-store library, API 4 (gcr-4 + gck-2) --
# what GTK 4 applications use (gcr 4 dropped the GTK 3 widgets of gcr 3).
# Installs next to the gcr component (gcr 3.41: gcr-base-3/gcr-ui-3/gck-1):
# every file has a different name -- libgcr-4.so.4 and libgck-2.so.2,
# include/gcr-4 and include/gck-2, gcr-4.pc/gck-2.pc, the gcr-4 message
# catalogue, gcr-viewer-gtk4 and libexec/gcr4-ssh-askpass -- and gcr 4
# installs no GSettings schema, icons or D-Bus services.
VERSION=4.4.1; GIT=https://gitlab.gnome.org/GNOME/gcr.git; REF=4.4.1
DEPS="glib libgcrypt p11-kit gtk4"
BUILDSYS=meson
# gtk4=true builds gcr-viewer-gtk4, the certificate viewer (the library
# itself does not link GTK). Introspection, Vala bindings and the API
# documentation are off, as in the gcr recipe. The SSH agent
# (gcr-ssh-agent) is off as in gcr 3: it is a systemd socket-activated user
# service with no place on QNX. The crypto backend is libgcrypt (the default,
# as in gcr 3). gpg_path names where the gnupg component installs gpg on the
# target: without it meson looks for gpg on the build machine and bakes that
# path in (it is only run for OpenPGP key listing, so gnupg is not a DEPS).
MESON_ARGS_EXTRA=( -Dgtk_doc=false -Dintrospection=false -Dvapi=false
                   -Dgtk4=true -Dssh_agent=false -Dsystemd=disabled
                   -Dcrypto=libgcrypt -Dgpg_path=$PREFIX/bin/gpg )
