# xdg-desktop-portal 1.22.2

> D-Bus portal frontend: file chooser, open-uri, settings, notifications and more for sandboxed and host apps

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/flatpak/xdg-desktop-portal.git (tag `1.22.2`) |
| Build system | Meson |
| QNX patches | 5 |
| Build dependencies | [`glib`](../glib/) [`json-glib`](../json-glib/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gstreamer`](../gstreamer/) [`gst-plugins-base`](../gst-plugins-base/) [`dbus`](../dbus/) [`gettext`](../gettext/) |
| Run-time dependencies | [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`json-glib`](../json-glib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xdg_desktop_portal`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xdg-desktop-portal` (programs, shared libraries, run-time data) and `xdg-desktop-portal-dev` (headers, pkg-config/CMake files, static libraries; needs `xdg-desktop-portal`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xdg-desktop-portal`](https://openqnx.github.io/oss/package/x86_64/xdg-desktop-portal.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xdg-desktop-portal.html)) · [`xdg-desktop-portal-dev`](https://openqnx.github.io/oss/package/x86_64/xdg-desktop-portal-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xdg-desktop-portal-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xdg-desktop-portal` (dependencies come along); one version: `apk add xdg-desktop-portal=<version>` | `apk del xdg-desktop-portal` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xdg-desktop-portal` (dependencies first) | `oss-get remove xdg-desktop-portal` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xdg-desktop-portal-dev` the same way, by its own name (`apk add xdg-desktop-portal-dev`, `oss-get install xdg-desktop-portal-dev`, by hand with its own file and list `xdg-desktop-portal-dev.list`); remove it before `xdg-desktop-portal`, which it needs.

```sh
# on the QNX target, as root
apk add xdg-desktop-portal xdg-desktop-portal-dev
apk add qnx-test-xdg-desktop-portal && /usr/local/bin/qnx-port-tests/test_xdg_desktop_portal    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xdg-desktop-portal xdg-desktop-portal-dev qnx-test-xdg-desktop-portal
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xdg-desktop-portal.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xdg-desktop-portal.list
rm var/lib/manual/xdg-desktop-portal.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xdg-desktop-portal` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (30 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib json-glib gdk-pixbuf gstreamer gst-plugins-base dbus gettext
```

<details><summary>Full build chain (30)</summary>

[`bzip2`](../bzip2/) [`dbus`](../dbus/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`json-glib`](../json-glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libtheora`](../libtheora/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.22.2 --recurse-submodules --shallow-submodules \
    https://github.com/flatpak/xdg-desktop-portal.git src/xdg-desktop-portal
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/xdg-desktop-portal < ports/xdg-desktop-portal/patches/0001-qnx-build-without-fuse-pipewire-libglnx.patch
patch -p1 -d src/xdg-desktop-portal < ports/xdg-desktop-portal/patches/0002-qnx-callers-without-proc-and-pidfd.patch
patch -p1 -d src/xdg-desktop-portal < ports/xdg-desktop-portal/patches/0003-qnx-sealed-fd-private-copy.patch
patch -p1 -d src/xdg-desktop-portal < ports/xdg-desktop-portal/patches/0004-qnx-permission-db-statfs.patch
patch -p1 -d src/xdg-desktop-portal < ports/xdg-desktop-portal/patches/0005-pc-interfaces-dir-in-sysroot.patch
```

**[`0001-qnx-build-without-fuse-pipewire-libglnx.patch`](patches/0001-qnx-build-without-fuse-pipewire-libglnx.patch)** — Build on QNX without FUSE, PipeWire and libglnx.

> Three things the build asks for unconditionally do not exist on QNX:
> - fuse3: QNX has no FUSE. Only xdg-document-portal (a FUSE file system)
>   needs it; xdg-permission-store, built in the same directory, does not.
> - libpipewire-0.3: no PipeWire port. The camera, screen-cast and
>   remote-desktop portals are PipeWire clients, and the clipboard portal
>   works on remote-desktop sessions.
> - libglnx: written for Linux system calls (openat2, statx, O_PATH); only
>   the trash portal uses it.
> For host 'qnx' those dependencies are optional and the parts that need
> them are left out, together with the game-mode and realtime portals,
> which translate process ids between Linux pid namespaces. Everything
> else is built: the portal frontend with the file chooser, open-uri,
> settings, notification, inhibit, print, screenshot, account, email,
> secret, wallpaper, background, global-shortcuts, input-capture,
> dynamic-launcher, network/memory/power monitors and proxy resolver
> interfaces, and the permission store.

Touches: `meson.build`, `src/meson.build`, `document-portal/meson.build`, `src/xdp-context.c` · Upstream status: QNX-specific

**[`0002-qnx-callers-without-proc-and-pidfd.patch`](patches/0002-qnx-callers-without-proc-and-pidfd.patch)** — Identify callers on QNX without /proc, pidfds and pid namespaces.

> - xdp-app-info.c: Flatpak, Snap and linyaps apps are recognised through
>   /proc/<pid>/root and Linux namespaces; on QNX every caller is a host
>   app. The path behind a file descriptor a caller passes in is read from
>   the /proc/self/fd link; QNX has no such link, so the path is asked from
>   the file's resource manager with g_unix_fd_query_path() (the QNX port of
>   GLib implements it with iofdinfo()). The identity check that follows
>   (same device and inode as the descriptor) is unchanged. O_PATH does not
>   exist either, so that branch is compiled only where the flag does.
> - xdp-utils.c: pidfd_open(), the PIDFD_GET_PID_NAMESPACE ioctl and the
>   /proc walkers have no QNX counterpart; the functions answer "not
>   supported" there, and mapping pids between namespaces is the identity.
>   <sys/random.h> and getrandom() are missing: the key comes from
>   /dev/urandom. <sys/syscall.h> is not included.
> - xdp-app-info-host.c: do not try (and warn about) getting a pidfd for
>   each caller.
> - xdp-utils.h: include <dirent.h> for the DIR in a prototype, which other
>   C libraries bring in indirectly.

Touches: `src/xdp-app-info.c`, `src/xdp-app-info-host.c`, `src/xdp-utils.c`, `src/xdp-utils.h` · Upstream status: QNX-specific

**[`0003-qnx-sealed-fd-private-copy.patch`](patches/0003-qnx-sealed-fd-private-copy.patch)** — Sealed file descriptors on QNX: a private copy instead of a sealed memfd.

> XdpSealedFd holds data (a notification icon or sound, a launcher icon)
> that the sender must not be able to change after the portal has validated
> it. On Linux that is a memfd with F_SEAL_* seals; QNX has neither
> memfd_create() nor seals. There the data is copied into a file of the
> portal's own in the user's runtime directory (mode 0600), which gives the
> same guarantee: the sender has no handle on the copy. The file is removed
> when the object is finalized. It keeps its name until then because the
> sound validator gives GStreamer a URI: "file:///proc/self/fd/N" on Linux,
> the file's own path (asked with g_unix_fd_query_path()) on QNX.

Touches: `src/xdp-sealed-fd.c`, `src/validate-sound.c` · Upstream status: QNX-specific

**[`0004-qnx-permission-db-statfs.patch`](patches/0004-qnx-permission-db-statfs.patch)** — permission-db: no statfs() magic-number test on QNX.

> is_on_nfs() compares statfs().f_type with the Linux NFS magic number to
> avoid mmap() on NFS. QNX has no <sys/statfs.h> and its statvfs() names
> the file system by string; the function answers "no" there.

Touches: `document-portal/permission-db.c` · Upstream status: QNX-specific

**[`0005-pc-interfaces-dir-in-sysroot.patch`](patches/0005-pc-interfaces-dir-in-sysroot.patch)** — xdg-desktop-portal.pc: interfaces_dir is a build-time location.

> Portal backends read the D-Bus interface descriptions from interfaces_dir
> while they are built. In a cross build that directory is inside the
> sysroot, but pkg-config puts the sysroot only in front of -I and -L, not
> of other variables, so the backend looks for the files in the build
> machine's own /usr. Say so in the variable with ${pc_sysrootdir}, as
> wayland-protocols does for pkgdatadir; without a sysroot it expands to
> nothing.

Touches: `meson.build` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/xdg-desktop-portal src/xdg-desktop-portal \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dgeoclue=disabled \
      -Dgudev=disabled \
      -Dsystemd=disabled \
      -Dflatpak-interfaces=disabled \
      -Dsandboxed-image-validation=disabled \
      -Dsandboxed-sound-validation=disabled \
      -Dtests=disabled \
      -Dinstalled-tests=false \
      -Ddocumentation=disabled \
      -Dman-pages=disabled
ninja -C build/$QNX_ARCH/xdg-desktop-portal
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/xdg-desktop-portal install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xdg-desktop-portal: the D-Bus service (org.freedesktop.portal.Desktop) through which applications ask the desktop for a file chooser, to open a URI, for the desktop settings (colour scheme, fonts), notifications, printing, screenshots and more; GTK, Qt and libportal use it when it is on the session bus. It does not draw anything itself: a backend such as xdg-desktop-portal-gtk provides the dialogs. Installed with it: xdg-permission-store (which app may do what) and the D-Bus interface descriptions that backends are built from. QNX build: without the document portal (a FUSE file system), the PipeWire portals (camera, screen-cast, remote-desktop, clipboard), the trash, game-mode and realtime portals; every caller is a host app (there are no Flatpak or Snap sandboxes). See patches/.
- json-glib: permission and notification data. gdk-pixbuf: the icon validator. gstreamer, gst-plugins-base (pbutils): the sound validator. dbus: the session bus that starts the services. gettext: translations.
- The two Meson subprojects (gvdb for the permission store, and libglnx, which the QNX build does not use) come from the commits pinned in subprojects/*.wrap. bubblewrap (the sandbox the validators can run in) does not exist on QNX: both validators run unsandboxed, as upstream's options allow. geoclue, gudev, systemd: not ported. tests: need pytest, dbusmock, umockdev.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xdg-desktop-portal`.

### 5. What it installs

106 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/xdg-desktop-portal` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xdg-desktop-portal
ls dists/8.0/*/ | grep '^xdg-desktop-portal-'
```

This writes `xdg-desktop-portal-<ver>-r0.tar.gz` (run time) and `xdg-desktop-portal-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xdg-desktop-portal
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xdg-desktop-portal-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xdg-desktop-portal-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xdg_desktop_portal`](../../tests/src/) links xdg-desktop-portal the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xdg-desktop-portal`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xdg-desktop-portal
/usr/local/bin/qnx-port-tests/test_xdg_desktop_portal
```

```
== xdg-desktop-portal ==
  ok   ...
PASS xdg-desktop-portal
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xdg_desktop_portal` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xdg_desktop_portal`](../../tests/src/) -- a program linked against xdg-desktop-portal the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - portal service, permission store and both validators installed
   - D-Bus service files installed
   - service file starts …/xdg-desktop-portal
   - portal and backend interface descriptions installed
   - xdg-desktop-portal.pc: version 1.22.2, interfaces_dir
   - no document portal (needs FUSE)
   - validate-icon: 4x4 PNG accepted (format=png, width=4)
   - validate-icon: 4x2 PNG rejected (not square)
   - validate-icon: text file rejected
   - validate-icon: unknown ruleset is an error
   - permission store activated; SetPermission creates table and entry
   - Lookup: both apps' permissions of item1
   - GetPermission: ['yes', 'no']
   - List: item1 and item2
   - DeletePermission removes one app, keeps the other
   - Delete removes item2
   - Lookup of an unknown id is a NotFound error
   - SetPermission without create on a missing entry is an error
   - table written to \…/flatpak/db/qnxtest
   - portal service activated, owns …
   - exports ProxyResolver, NetworkMonitor, MemoryMonitor, PowerProfileMonitor, FileChooser, Settings
   - none of the portals the QNX build leaves out is exported
   - ProxyResolver.Lookup: ['direct://']
   - ProxyResolver version property: 1
   - FileChooser version property: …>,)/\1/p' pv.out)
   - ... and 2 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xdg-desktop-portal 1.22.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/xdg-desktop-portal-1.22.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xdg-desktop-portal 1.22.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xdg-desktop-portal-1.22.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xdg-desktop-portal 1.22.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xdg-desktop-portal-1.22.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xdg-desktop-portal 1.22.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/xdg-desktop-portal-1.22.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xdg-desktop-portal 1.22.2-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xdg-desktop-portal-1.22.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xdg-desktop-portal 1.22.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/xdg-desktop-portal-1.22.2-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.22.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xdg-desktop-portal=<version>`), sources in `ported/xdg-desktop-portal/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xdg-desktop-portal`; port one with `scripts/port-update xdg-desktop-portal`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
