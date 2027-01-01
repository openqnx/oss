# xfce4-notifyd 0.9.7

> Xfce notification daemon (org.freedesktop.Notifications), log, settings and panel plugin

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.xfce.org/src/apps/xfce4-notifyd/0.9/xfce4-notifyd-0.9.7.tar.bz2 |
| SHA-256 | `170d18fd5f40cce823ffc7ae3d7e21644007c3f45808ab4835f0401d21b3516a` |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gtk3`](../gtk3/) [`libxfce4util`](../libxfce4util/) [`libxfce4ui`](../libxfce4ui/) [`xfconf`](../xfconf/) [`xfce4-panel`](../xfce4-panel/) [`libnotify`](../libnotify/) [`sqlite`](../sqlite/) [`gtk-layer-shell`](../gtk-layer-shell/) [`wayland`](../wayland/) [`libcanberra`](../libcanberra/) |
| Run-time dependencies | [`at-spi2-core`](../at-spi2-core/) [`cairo`](../cairo/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gtk-layer-shell`](../gtk-layer-shell/) [`gtk3`](../gtk3/) [`libcanberra`](../libcanberra/) [`libnotify`](../libnotify/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`sqlite`](../sqlite/) [`xfce4-panel`](../xfce4-panel/) [`xfconf`](../xfconf/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xfce4_notifyd`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xfce4-notifyd` (programs, shared libraries, run-time data) and `xfce4-notifyd-dev` (headers, pkg-config/CMake files, static libraries; needs `xfce4-notifyd`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xfce4-notifyd`](https://openqnx.github.io/oss/package/x86_64/xfce4-notifyd.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xfce4-notifyd.html)) · [`xfce4-notifyd-dev`](https://openqnx.github.io/oss/package/x86_64/xfce4-notifyd-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xfce4-notifyd-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xfce4-notifyd` (dependencies come along); one version: `apk add xfce4-notifyd=<version>` | `apk del xfce4-notifyd` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xfce4-notifyd` (dependencies first) | `oss-get remove xfce4-notifyd` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xfce4-notifyd-dev` the same way, by its own name (`apk add xfce4-notifyd-dev`, `oss-get install xfce4-notifyd-dev`, by hand with its own file and list `xfce4-notifyd-dev.list`); remove it before `xfce4-notifyd`, which it needs.

```sh
# on the QNX target, as root
apk add xfce4-notifyd xfce4-notifyd-dev
apk add qnx-test-xfce4-notifyd && /usr/local/bin/qnx-port-tests/test_xfce4_notifyd    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xfce4-notifyd xfce4-notifyd-dev qnx-test-xfce4-notifyd
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xfce4-notifyd.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xfce4-notifyd.list
rm var/lib/manual/xfce4-notifyd.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xfce4-notifyd` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (76 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel libnotify sqlite gtk-layer-shell wayland libcanberra
```

<details><summary>Full build chain (76)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`exo`](../exo/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`garcon`](../garcon/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`gtk-layer-shell`](../gtk-layer-shell/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libcanberra`](../libcanberra/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libnotify`](../libnotify/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libtheora`](../libtheora/) [`libtool`](../libtool/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`libxfce4windowing`](../libxfce4windowing/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xfce4-panel`](../xfce4-panel/) [`xfconf`](../xfconf/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.xfce.org/src/apps/xfce4-notifyd/0.9/xfce4-notifyd-0.9.7.tar.bz2
mkdir -p dist src/xfce4-notifyd
curl -fL -o dist/$(basename $URL) $URL
echo "170d18fd5f40cce823ffc7ae3d7e21644007c3f45808ab4835f0401d21b3516a  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/xfce4-notifyd --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/xfce4-notifyd src/xfce4-notifyd \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dx11=disabled \
      -Dwayland=enabled \
      -Dsound=enabled \
      -Dsystemd=disabled \
      -Ddbus-start-daemon=true \
      -Dxdg-autostart=true \
      -Dtests=false
ninja -C build/$QNX_ARCH/xfce4-notifyd
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/xfce4-notifyd install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xfce4-notifyd: the Xfce notification daemon -- the org.freedesktop.Notifications service that shows the pop-ups programs send with libnotify/notify-send, keeps a log of them (SQLite, ~/.cache/xfce4/notifyd/log.sqlite), a settings dialog (xfce4-notifyd-config) and a panel plugin with the recent notifications and a "do not disturb" switch. The session bus starts it on the first notification (share/dbus-1/services), and etc/xdg/autostart starts it with the session.
- Release tarball, as for every Xfce package here: it carries the generated sources a git checkout makes with xfce4-dev-tools.
- libcanberra: the notification sounds (libcanberra-gtk3).
- dbus: the daemon is a session-bus service; xfconf: its settings (xfconfd).
- - Wayland only, as the rest of this Xfce (libxfce4windowing --disable-x11): the pop-ups are wlr-layer-shell surfaces (gtk-layer-shell) on labwc; - notification sounds through libcanberra: a notification's "sound-file" or "sound-name" hint is played (GStreamer output), unless the notification has "suppress-sound" or the settings mute sounds (/mute-sounds in xfconf); a sound name needs a sound theme installed; - no systemd user unit (QNX has no systemd): the D-Bus activation files and the XDG autostart entry start the daemon.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xfce4-notifyd`.

### 5. What it installs

81 files under `/usr/local`, 1 programs.

```
/usr/local/bin/xfce4-notifyd-config
```

The complete list is `stage/<arch>/.manifest/xfce4-notifyd` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xfce4-notifyd
ls dists/8.0/*/ | grep '^xfce4-notifyd-'
```

This writes `xfce4-notifyd-<ver>-r0.tar.gz` (run time) and `xfce4-notifyd-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xfce4-notifyd
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xfce4-notifyd-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xfce4-notifyd-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xfce4_notifyd`](../../tests/src/) links xfce4-notifyd the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xfce4-notifyd`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xfce4-notifyd
/usr/local/bin/qnx-port-tests/test_xfce4_notifyd
```

```
== xfce4-notifyd ==
  ok   ...
PASS xfce4-notifyd
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xfce4_notifyd` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xfce4_notifyd`](../../tests/src/) -- a program linked against xfce4-notifyd the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - labwc up (headless)
   - xfce4-notifyd --version: …
   - D-Bus activation files and XDG autostart entry
   - private D-Bus session bus
   - xfconf: log-level always
   - started by the bus; GetServerInformation: Xfce Notify Daemon 0.9.7
   - GetCapabilities lists actions and body
   - notify-send delivered a notification (id …)
   - Notify with an action and a hint: id …
   - replaces_id keeps the id
   - CloseNotification -> NotificationClosed (reason 3)
   - labwc still running with the pop-ups (layer-shell surfaces)
   - sound-file hint: libcanberra opened the file and read the whole WAV
   - suppress-sound: the sound file was not opened
   - log database …
   - org.xfce.Notifyd.Log.List returns the logged notification
   - Log.HasUnread: true
   - Log.MarkAllRead
   - do-not-disturb: the notification went to the log, unread
   - xfce4-notifyd-config --help
   - panel plugin libnotification-plugin.so loads (ldd)
   - org.xfce.Notifyd.Quit ended the daemon

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-notifyd-0.9.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-notifyd-0.9.7-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r2 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-notifyd-0.9.7-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-notifyd-0.9.7-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-notifyd-0.9.7-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/x86_64/xfce4-notifyd-0.9.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/xfce4-notifyd-0.9.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r2 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/xfce4-notifyd-0.9.7-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/xfce4-notifyd-0.9.7-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-notifyd 0.9.7-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xfce4-notifyd-0.9.7-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.9.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xfce4-notifyd=<version>`), sources in `ported/xfce4-notifyd/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xfce4-notifyd`; port one with `scripts/port-update xfce4-notifyd`.

<details><summary>recipe.sh</summary>

```bash
# xfce4-notifyd: the Xfce notification daemon -- the org.freedesktop.Notifications
# service that shows the pop-ups programs send with libnotify/notify-send, keeps
# a log of them (SQLite, ~/.cache/xfce4/notifyd/log.sqlite), a settings dialog
# (xfce4-notifyd-config) and a panel plugin with the recent notifications and a
# "do not disturb" switch. The session bus starts it on the first notification
# (share/dbus-1/services), and etc/xdg/autostart starts it with the session.
VERSION=0.9.7
# Release tarball, as for every Xfce package here: it carries the generated
# sources a git checkout makes with xfce4-dev-tools.
TARBALL=https://archive.xfce.org/src/apps/xfce4-notifyd/0.9/xfce4-notifyd-0.9.7.tar.bz2
SHA256=170d18fd5f40cce823ffc7ae3d7e21644007c3f45808ab4835f0401d21b3516a
# libcanberra: the notification sounds (libcanberra-gtk3).
DEPS="glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel libnotify sqlite gtk-layer-shell wayland libcanberra"
# dbus: the daemon is a session-bus service; xfconf: its settings (xfconfd).
RUNTIME_DEPS="dbus xfconf"
BUILDSYS=meson
# - Wayland only, as the rest of this Xfce (libxfce4windowing --disable-x11):
#   the pop-ups are wlr-layer-shell surfaces (gtk-layer-shell) on labwc;
# - notification sounds through libcanberra: a notification's "sound-file"
#   or "sound-name" hint is played (GStreamer output), unless the
#   notification has "suppress-sound" or the settings mute sounds
#   (/mute-sounds in xfconf); a sound name needs a sound theme installed;
# - no systemd user unit (QNX has no systemd): the D-Bus activation files and
#   the XDG autostart entry start the daemon.
MESON_ARGS_EXTRA=( -Dx11=disabled -Dwayland=enabled -Dsound=enabled -Dsystemd=disabled
                   -Ddbus-start-daemon=true -Dxdg-autostart=true -Dtests=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
