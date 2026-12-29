# gvfs: the GIO virtual file system. A GIO module (libgvfsdbus.so) lets every
# GLib/GTK program open URIs that are not local files -- trash:///,
# recent:///, computer:///, network:///, sftp://, ftp://, http(s)://,
# dav(s)://, smb://, archive:// -- through gvfsd, a per-user daemon started
# over D-Bus that runs one small backend process per mount. gvfsd-metadata
# keeps per-file metadata (emblems, notes, the view a file manager used).
# File managers (pcmanfm, nautilus-like browsers), the GTK file chooser and
# "gio mount/list/copy" use it.
VERSION=1.62.0
TARBALL=https://download.gnome.org/sources/gvfs/1.62/gvfs-1.62.0.tar.xz
SHA256=dd8e6c255fd3bed5eeb190b59027c88b38e63c1be0932ddce9cfeb48f3c43d0f
BUILDSYS=meson
# gsettings-desktop-schemas: proxy settings for the http backend. dbus: the
# session bus and the place of the service files. libsoup, libxml2: http
# and WebDAV. libsecret, gcr4: stored passwords and certificate prompts.
# samba: smb:// (libsmbclient).
# libarchive: archive://. openssh (run time): the sftp backend runs ssh.
DEPS="glib gsettings-desktop-schemas dbus libsoup libxml2 libsecret gcr4 samba libarchive gettext"
RUNTIME_DEPS="dbus gsettings-desktop-schemas"
# Left out, each for a missing piece on QNX:
#   fuse           no FUSE (the ~/.gvfs style mount of every backend)
#   udisks2, gudev, cdda, gphoto2, mtp, libusb
#                  no udev/udisks: the volume monitors and device backends
#                  are found through them
#   admin          polkit and libcap
#   logind         systemd-logind
#   goa, google, onedrive   gnome-online-accounts, libgdata, msgraph
#   dnssd          avahi is built without its GLib main-loop library
#   wsdd           runs the Linux wsdd daemon
#   afc, nfs, bluray        libimobiledevice volume monitor needs gudev;
#                  libnfs and libbluray are not ported
#   afp            Apple's old file protocol; gcrypt is only used by it
# systemd user units and tmpfiles.d entries are not installed.
MESON_ARGS_EXTRA=( -Dfuse=false -Dudisks2=false -Dgudev=false -Dcdda=false
                   -Dgphoto2=false -Dmtp=false -Dlibusb=false -Dadmin=false
                   -Dlogind=false -Dgoa=false -Dgoogle=false -Donedrive=false
                   -Ddnssd=false -Dwsdd=false -Dafc=false -Dnfs=false
                   -Dbluray=false -Dafp=false
                   -Dhttp=true -Dsftp=true -Dsmb=true -Darchive=true
                   -Dgcr=true -Dgcrypt=false -Dkeyring=true
                   -Dsystemduserunitdir=no -Dtmpfilesdir=no
                   -Dman=false -Ddevel_utils=false -Dinstalled_tests=false
                   -Dunit_tests=false )
# libsmbclient's private libraries are in lib/samba (it has the run path to
# them): the linker needs that directory too, or neither the smb backends nor
# Meson's test for smbc_readdirplus2() link. It goes in a copy of the cross
# file, because -Dc_link_args would replace the cross file's arguments.
do_configure() {
  local cf="$B/cross.ini" nf=()
  sed -e "s#^\(c\(pp\)\?_link_args *= *\[\)#\1'-Wl,-rpath-link,$STAGE$PREFIX/lib/samba', #" \
      "$QNX_MESON_DIR/meson-$arch.ini" > "$cf" &&
    [ "$(grep -c "rpath-link,$STAGE$PREFIX/lib/samba'" "$cf")" = 2 ] || { echo "cross file: link arguments not found"; return 1; }
  [ -f "$QNX_MESON_DIR/meson-native.ini" ] && nf=( --native-file "$QNX_MESON_DIR/meson-native.ini" )
  meson setup "$B" "$S" --cross-file "$cf" "${nf[@]}" \
    --prefix="$PREFIX" --buildtype=release --default-library=both "${MESON_ARGS_EXTRA[@]}"
}
# -k 0: a failed build reports every file that does not compile, not only the first.
do_build() { ninja -C "$B" -k 0; }
