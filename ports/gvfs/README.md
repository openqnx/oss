# gvfs 1.62.0

> GIO virtual file system: trash, recent, network, sftp, ftp, http/dav, smb and archive backends

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://download.gnome.org/sources/gvfs/1.62/gvfs-1.62.0.tar.xz |
| SHA-256 | `dd8e6c255fd3bed5eeb190b59027c88b38e63c1be0932ddce9cfeb48f3c43d0f` |
| Build system | Meson |
| QNX patches | 5 |
| Build dependencies | [`glib`](../glib/) [`gsettings-desktop-schemas`](../gsettings-desktop-schemas/) [`dbus`](../dbus/) [`libsoup`](../libsoup/) [`libxml2`](../libxml2/) [`libsecret`](../libsecret/) [`gcr4`](../gcr4/) [`samba`](../samba/) [`libarchive`](../libarchive/) [`gettext`](../gettext/) |
| Run-time dependencies | [`gcr4`](../gcr4/) [`gettext`](../gettext/) [`glib`](../glib/) [`libarchive`](../libarchive/) [`libsecret`](../libsecret/) [`libsoup`](../libsoup/) [`libxml2`](../libxml2/) [`samba`](../samba/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gvfs`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `gvfs`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gvfs`](https://openqnx.github.io/oss/package/x86_64/gvfs.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gvfs.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gvfs` (dependencies come along); one version: `apk add gvfs=<version>` | `apk del gvfs` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gvfs` (dependencies first) | `oss-get remove gvfs` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-gvfs && /usr/local/bin/qnx-port-tests/test_gvfs    # its on-target test, from tests-8.0.6-<arch>-g
apk del gvfs qnx-test-gvfs
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gvfs.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gvfs.list
rm var/lib/manual/gvfs.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gvfs` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (72 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gsettings-desktop-schemas dbus libsoup libxml2 libsecret gcr4 samba libarchive gettext
```

<details><summary>Full build chain (72)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gcr4`](../gcr4/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`graphene`](../graphene/) [`graphite2`](../graphite2/) [`gsettings-desktop-schemas`](../gsettings-desktop-schemas/) [`gtk4`](../gtk4/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libarchive`](../libarchive/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libgcrypt`](../libgcrypt/) [`libgpg-error`](../libgpg-error/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libpsl`](../libpsl/) [`libsecret`](../libsecret/) [`libsoup`](../libsoup/) [`libtasn1`](../libtasn1/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcrypt`](../libxcrypt/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`nghttp2`](../nghttp2/) [`openssl`](../openssl/) [`p11-kit`](../p11-kit/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`samba`](../samba/) [`sqlite`](../sqlite/) [`tdb`](../tdb/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://download.gnome.org/sources/gvfs/1.62/gvfs-1.62.0.tar.xz
mkdir -p dist src/gvfs
curl -fL -o dist/$(basename $URL) $URL
echo "dd8e6c255fd3bed5eeb190b59027c88b38e63c1be0932ddce9cfeb48f3c43d0f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gvfs --strip-components=1
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gvfs < ports/gvfs/patches/0001-meson-statvfs-without-statfs.patch
patch -p1 -d src/gvfs < ports/gvfs/patches/0002-no-sys-errno-h.patch
patch -p1 -d src/gvfs < ports/gvfs/patches/0003-qnx-memset-s-for-passwords.patch
patch -p1 -d src/gvfs < ports/gvfs/patches/0004-smb-include-sys-time-h.patch
patch -p1 -d src/gvfs < ports/gvfs/patches/0005-qnx-declare-login-tty.patch
```

**[`0001-meson-statvfs-without-statfs.patch`](patches/0001-meson-statvfs-without-statfs.patch)** — meson: accept a system that has statvfs() but no statfs().

> The configuration stops with "unable to determine number of arguments to
> statfs()" when neither the 2-argument nor the 4-argument call compiles.
> QNX has no statfs() at all, only statvfs(). The one user, metabuilder.c,
> already falls back to statvfs() (with f_basetype) when HAVE_STATFS is not
> defined, so the missing function is an error only when statvfs() is
> missing as well.

Touches: `meson.build` · Upstream status: Pending

**[`0002-no-sys-errno-h.patch`](patches/0002-no-sys-errno-h.patch)** — gvfsdaemon: do not include <sys/errno.h>.

> <errno.h>, included on the next line, is the standard header;
> <sys/errno.h> is where some C libraries keep its contents and does not
> exist on QNX.

Touches: `daemon/gvfsdaemon.c` · Upstream status: Pending

**[`0003-qnx-memset-s-for-passwords.patch`](patches/0003-qnx-memset-s-for-passwords.patch)** — Clear passwords with memset_s() on QNX.

> gvfs_free_password() calls explicit_bzero(), which the QNX C library
> does not have (the build warned about an implicit declaration and the
> programs would not link). memset_s() is the C library's function that
> the compiler may not optimise away. <string.h> is included for it and
> for strlen().

Touches: `common/gvfsutils.h` · Upstream status: Inappropriate [QNX specific]

**[`0004-smb-include-sys-time-h.patch`](patches/0004-smb-include-sys-time-h.patch)** — smb backend: include <sys/time.h> for struct timeval.

> do_set_attribute() fills a struct timeval array for smbc utimes. The
> file relied on another header to bring <sys/time.h> in; on QNX none
> does ("array type has incomplete element type 'struct timeval'").

Touches: `daemon/gvfsbackendsmb.c` · Upstream status: Pending

**[`0005-qnx-declare-login-tty.patch`](patches/0005-qnx-declare-login-tty.patch)** — sftp backend: declare login_tty() on QNX.

> pty_open.c gets login_tty() from <utmp.h> or <util.h>. QNX has the
> function in its C library but declares it in <unix.h>, which nothing
> here includes, so the call was an implicit declaration. Declare it:
> <unix.h> itself also brings in termcap and 4.4BSD macros that this file
> has no use for.

Touches: `daemon/pty_open.c` · Upstream status: Inappropriate [QNX specific]

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gvfs; B=build/$QNX_ARCH/gvfs; mkdir -p $B
```

```bash
do_configure() {
  local cf="$B/cross.ini" nf=()
  sed -e "s#^\(c\(pp\)\?_link_args *= *\[\)#\1'-Wl,-rpath-link,$STAGE$PREFIX/lib/samba', #" \
      "$QNX_MESON_DIR/meson-$arch.ini" > "$cf" &&
    [ "$(grep -c "rpath-link,$STAGE$PREFIX/lib/samba'" "$cf")" = 2 ] || { echo "cross file: link arguments not found"; return 1; }
  [ -f "$QNX_MESON_DIR/meson-native.ini" ] && nf=( --native-file "$QNX_MESON_DIR/meson-native.ini" )
  meson setup "$B" "$S" --cross-file "$cf" "${nf[@]}" \
    --prefix="$PREFIX" --buildtype=release --default-library=both "${MESON_ARGS_EXTRA[@]}"
}
```

```bash
do_build() { ninja -C "$B" -k 0; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gvfs: the GIO virtual file system. A GIO module (libgvfsdbus.so) lets every GLib/GTK program open URIs that are not local files -- trash:///, recent:///, computer:///, network:///, sftp://, ftp://, http(s)://, dav(s)://, smb://, archive:// -- through gvfsd, a per-user daemon started over D-Bus that runs one small backend process per mount. gvfsd-metadata keeps per-file metadata (emblems, notes, the view a file manager used). File managers (pcmanfm, nautilus-like browsers), the GTK file chooser and "gio mount/list/copy" use it.
- gsettings-desktop-schemas: proxy settings for the http backend. dbus: the session bus and the place of the service files. libsoup, libxml2: http and WebDAV. libsecret, gcr4: stored passwords and certificate prompts. samba: smb:// (libsmbclient). libarchive: archive://. openssh (run time): the sftp backend runs ssh.
- Left out, each for a missing piece on QNX: fuse           no FUSE (the ~/.gvfs style mount of every backend) udisks2, gudev, cdda, gphoto2, mtp, libusb no udev/udisks: the volume monitors and device backends are found through them admin          polkit and libcap logind         systemd-logind goa, google, onedrive   gnome-online-accounts, libgdata, msgraph dnssd          avahi is built without its GLib main-loop library wsdd           runs the Linux wsdd daemon afc, nfs, bluray        libimobiledevice volume monitor needs gudev; libnfs and libbluray are not ported afp            Apple's old file protocol; gcrypt is only used by it systemd user units and tmpfiles.d entries are not installed.
- libsmbclient's private libraries are in lib/samba (it has the run path to them): the linker needs that directory too, or neither the smb backends nor Meson's test for smbc_readdirplus2() link. It goes in a copy of the cross file, because -Dc_link_args would replace the cross file's arguments.
- -k 0: a failed build reports every file that does not compile, not only the first.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gvfs`.

### 5. What it installs

119 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/gvfs` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gvfs
ls dists/8.0/*/ | grep '^gvfs-'
```

This writes `gvfs-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gvfs
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gvfs-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gvfs-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gvfs`](../../tests/src/) links gvfs the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gvfs`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gvfs
/usr/local/bin/qnx-port-tests/test_gvfs
```

```
== gvfs ==
  ok   ...
PASS gvfs
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gvfs` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gvfs`](../../tests/src/) -- a program linked against gvfs the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - GIO module lib/gio/modules/libgvfsdbus.so installed
   - the module's libraries are all found (ldd)
   - gvfsd, 11 backends and gvfsd-metadata installed
   - 10 backend descriptions in share/gvfs/mounts
   - no FUSE daemon, no udisks2 monitor (not built for QNX)
   - D-Bus service files for gvfsd and gvfsd-metadata
   - gio info trash:///: answered through libgvfsdbus by gvfsd
   - gvfsd owns org.gtk.vfs.Daemon (started by D-Bus)
   - gio trash: the file left its directory
   - trash:/// lists the file
   - gio trash --empty: trash:/// is empty again
   - gio set metadata::qnx-test
   - metadata read back: hello gvfs
   - archive backend mounts a tar file
   - archive lists dir/member.txt
   - archive member read back byte for byte
   - archive unmounted
   - recent:/// lists
   - computer:/// lists
   - http backend: file from 127.0.0.1 read back
   - http backend: a missing file is an error

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gvfs 1.62.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gvfs-1.62.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gvfs 1.62.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gvfs-1.62.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gvfs 1.62.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gvfs-1.62.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gvfs 1.62.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gvfs-1.62.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gvfs 1.62.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gvfs-1.62.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gvfs 1.62.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gvfs-1.62.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.62.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gvfs=<version>`), sources in `ported/gvfs/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gvfs`; port one with `scripts/port-update gvfs`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
