# libcanberra 0.30

> XDG sound theme event sounds (GStreamer output), GTK 3 helpers and canberra-gtk-play

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://0pointer.de/lennart/projects/libcanberra/libcanberra-0.30.tar.xz |
| SHA-256 | `c2b671e67e0c288a69fc33dc1b6f1b534d07882c2aceed37004bf48c601afa72` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`glib`](../glib/) [`libtool`](../libtool/) [`libvorbis`](../libvorbis/) [`libogg`](../libogg/) [`gstreamer`](../gstreamer/) [`gst-plugins-base`](../gst-plugins-base/) [`gtk3`](../gtk3/) [`libx11`](../libx11/) |
| Run-time dependencies | [`at-spi2-core`](../at-spi2-core/) [`cairo`](../cairo/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gstreamer`](../gstreamer/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`libtool`](../libtool/) [`libvorbis`](../libvorbis/) [`libx11`](../libx11/) [`pango`](../pango/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libcanberra`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libcanberra` (programs, shared libraries, run-time data) and `libcanberra-dev` (headers, pkg-config/CMake files, static libraries; needs `libcanberra`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libcanberra`](https://openqnx.github.io/oss/package/x86_64/libcanberra.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libcanberra.html)) · [`libcanberra-dev`](https://openqnx.github.io/oss/package/x86_64/libcanberra-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libcanberra-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libcanberra` (dependencies come along); one version: `apk add libcanberra=<version>` | `apk del libcanberra` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libcanberra` (dependencies first) | `oss-get remove libcanberra` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libcanberra-dev` the same way, by its own name (`apk add libcanberra-dev`, `oss-get install libcanberra-dev`, by hand with its own file and list `libcanberra-dev.list`); remove it before `libcanberra`, which it needs.

```sh
# on the QNX target, as root
apk add libcanberra libcanberra-dev
apk add qnx-test-libcanberra && /usr/local/bin/qnx-port-tests/test_libcanberra    # its on-target test, from tests-8.0.6-<arch>-l
apk del libcanberra libcanberra-dev qnx-test-libcanberra
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libcanberra.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libcanberra.list
rm var/lib/manual/libcanberra.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libcanberra` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (66 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib libtool libvorbis libogg gstreamer gst-plugins-base gtk3 libx11
```

<details><summary>Full build chain (66)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libtheora`](../libtheora/) [`libtool`](../libtool/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://0pointer.de/lennart/projects/libcanberra/libcanberra-0.30.tar.xz
mkdir -p dist src/libcanberra
curl -fL -o dist/$(basename $URL) $URL
echo "c2b671e67e0c288a69fc33dc1b6f1b534d07882c2aceed37004bf48c601afa72  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libcanberra --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libcanberra < ports/libcanberra/patches/0001-gstreamer-1.0-decodebin.patch
patch -p1 -d src/libcanberra < ports/libcanberra/patches/0002-gtk-wayland-no-x11.patch
```

**[`0001-gstreamer-1.0-decodebin.patch`](patches/0001-gstreamer-1.0-decodebin.patch)** — GStreamer driver: use GStreamer 1.0's decodebin and its pad-added signal

> libcanberra 0.30 was moved to the GStreamer 1.0 API (gstreamer-1.0 in
> configure.ac) but its playback pipeline still asked for two GStreamer 0.10
> names: the element "decodebin2" and its "new-decoded-pad" signal. GStreamer
> 1.x has neither -- decodebin2 was renamed decodebin and the signal is the
> generic GstElement "pad-added", whose handler takes no "last" argument -- so
> every sound failed at gst_element_factory_make() with CA_ERROR_OOM and
> nothing played. Not specific to QNX: any GStreamer 1.x build of 0.30 has it.
> With it the GStreamer driver plays through decodebin, audioconvert,
> audioresample and autoaudiosink (QNX's sink, or fakesink when the target has
> no sound device).

Touches: `src/gstreamer.c` · Upstream status: Pending (generic GStreamer 1.0 fix; upstream has had no release since 0.30)

**[`0002-gtk-wayland-no-x11.patch`](patches/0002-gtk-wayland-no-x11.patch)** — GTK: call the X11 property helpers only on X11 displays (Wayland)

> libcanberra-gtk3 and its GTK module read X window properties (the
> _NET_WM_DESKTOP of a window, the root window's _NET_CURRENT_DESKTOP, a
> window's _XEMBED_INFO) and the window's XID through GDK's X11 calls without
> asking whether the display is an X11 one. This desktop runs GTK 3 on Wayland
> (labwc): there GDK_DISPLAY_XDISPLAY() is NULL and XGetWindowProperty() on it
> crashes the program -- xfce4-notifyd calls ca_gtk_proplist_set_for_widget()
> for every notification that has a sound. The helpers now answer "no desktop
> number" / "not an XEMBED window" and the XID property is left out unless the
> display and window really are X11 ones (GDK_IS_X11_DISPLAY/GDK_IS_X11_WINDOW);
> on X11 nothing changes. The distributions carry the same kind of fix
> ("gtk: Don't assume all GdkDisplays are GdkX11Displays").

Touches: `src/canberra-gtk-module.c`, `src/canberra-gtk.c` · Upstream status: Pending (not QNX-specific: any GTK 3 Wayland session)

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libcanberra && cd build/$QNX_ARCH/libcanberra
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libcanberra/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-static \
    --with-builtin=dso \
    --enable-gstreamer \
    --enable-null \
    --disable-alsa \
    --disable-oss \
    --disable-pulse \
    --disable-udev \
    --disable-tdb \
    --disable-gtk \
    --enable-gtk3 \
    --disable-lynx \
    --disable-gtk-doc \
    --with-systemdsystemunitdir=no
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libcanberra: the XDG sound theme event-sound library -- a program asks for a named event ("message-new-instant", "bell", "dialog-error") or a sound file and libcanberra looks the event up in the freedesktop sound theme and plays it; libcanberra-gtk3 fills in the window and application properties and follows GTK's sound settings; canberra-gtk-play plays an event or a file from the shell. xfce4-notifyd's notification sounds use it. 0.30 is the last release (2012); the two patches bring it up to date for this desktop.
- libtool: libltdl, with which the library loads its output drivers; libvorbis/libogg: it reads Ogg Vorbis (and WAV) sound files itself; gtk3 (with its X11 headers, libx11): libcanberra-gtk3 and the GTK module.
- The GStreamer driver decodes with decodebin and plays with autoaudiosink: the base plugins (audioconvert, audioresample, the Ogg/Vorbis and WAV decoders of base and good) must be installed for any sound to come out.
- Output drivers (loaded as modules from lib/libcanberra-0.30, --with-builtin=dso): - gstreamer: the one that plays -- autoaudiosink picks gst-plugins-base's alsasink, which plays through the SDP's ALSA-compatible libasound to io-snd (and GStreamer falls back to a fake sink where there is no sound); - null: plays nothing and reports success (CANBERRA_DRIVER=null, tests); - no alsa driver of its own: the GStreamer driver already reaches the same libasound, so there is one sound path to keep working, and the SDP has no alsa.pc for libcanberra's configure; no oss (no /dev/dsp), no pulse (PulseAudio is not ported), no udev (Linux); - no tdb lookup cache (optional; every lookup reads the theme directory), no GTK 2 (not ported), no systemd units (canberra-boot needs udev anyway), no lynx (it renders the README at build time), no gtk-doc rebuild.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libcanberra`.

### 5. What it installs

21 files under `/usr/local`: 4 shared-library entries, 1 programs, 2 headers.

```
/usr/local/lib/libcanberra-gtk3.so
/usr/local/lib/libcanberra-gtk3.so.1
/usr/local/lib/libcanberra.so
/usr/local/lib/libcanberra.so.2
/usr/local/bin/canberra-gtk-play
```

The complete list is `stage/<arch>/.manifest/libcanberra` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libcanberra
ls dists/8.0/*/ | grep '^libcanberra-'
```

This writes `libcanberra-<ver>-r0.tar.gz` (run time) and `libcanberra-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libcanberra
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libcanberra-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libcanberra-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libcanberra`](../../tests/src/) links libcanberra the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libcanberra`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libcanberra
/usr/local/bin/qnx-port-tests/test_libcanberra
```

```
== libcanberra ==
  ok   ...
PASS libcanberra
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libcanberra` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libcanberra`](../../tests/src/) -- a program linked against libcanberra the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mkdtemp
   - theme sound qnx-test-event.wav written
   - tone.wav written (0.3 s, 440 Hz)
   - ca_strerror(CA_SUCCESS) = \"Success\"
   - ca_strerror(CA_ERROR_NOTFOUND)
   - ca_strerror(CA_ERROR_DISABLED)
   - ca_proplist_create
   - ca_proplist_sets(event.id)
   - ca_proplist_setf(window.x)
   - ca_proplist_set (binary value)
   - a property set again replaces its value
   - ca_context_create
   - set_driver(null)
   - change_props(application.name, application.id)
   - ca_context_open with the null driver (module libcanberra-null)
   - null driver: play(bell) succeeds without playing
   - null driver: play_full calls back with success
   - null driver: cache is not supported
   - ca_context_destroy
   - a driver that does not exist does not open
   - ca_context_open with the default driver (GStreamer)
   - GStreamer driver played tone.wav to the end (callback: Success)
   - event id qnx-test-event found in the XDG theme qnxtest and played
   - an event id no theme has: CA_ERROR_NOTFOUND
   - a missing file: CA_ERROR_NOTFOUND
   - ... and 2 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcanberra 0.30-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/libcanberra-0.30-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcanberra 0.30-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libcanberra-0.30-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcanberra 0.30-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libcanberra-0.30-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcanberra 0.30-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/libcanberra-0.30-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcanberra 0.30-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/libcanberra-0.30-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcanberra 0.30-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libcanberra-0.30-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.30**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libcanberra=<version>`), sources in `ported/libcanberra/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libcanberra`; port one with `scripts/port-update libcanberra`.

<details><summary>recipe.sh</summary>

```bash
# libcanberra: the XDG sound theme event-sound library -- a program asks for a
# named event ("message-new-instant", "bell", "dialog-error") or a sound file
# and libcanberra looks the event up in the freedesktop sound theme and plays
# it; libcanberra-gtk3 fills in the window and application properties and
# follows GTK's sound settings; canberra-gtk-play plays an event or a file from
# the shell. xfce4-notifyd's notification sounds use it. 0.30 is the last
# release (2012); the two patches bring it up to date for this desktop.
VERSION=0.30
TARBALL=https://0pointer.de/lennart/projects/libcanberra/libcanberra-0.30.tar.xz
SHA256=c2b671e67e0c288a69fc33dc1b6f1b534d07882c2aceed37004bf48c601afa72
# libtool: libltdl, with which the library loads its output drivers;
# libvorbis/libogg: it reads Ogg Vorbis (and WAV) sound files itself;
# gtk3 (with its X11 headers, libx11): libcanberra-gtk3 and the GTK module.
DEPS="glib libtool libvorbis libogg gstreamer gst-plugins-base gtk3 libx11"
# The GStreamer driver decodes with decodebin and plays with autoaudiosink:
# the base plugins (audioconvert, audioresample, the Ogg/Vorbis and WAV
# decoders of base and good) must be installed for any sound to come out.
RUNTIME_DEPS="gst-plugins-base gst-plugins-good"
BUILDSYS=autotools
# Output drivers (loaded as modules from lib/libcanberra-0.30, --with-builtin=dso):
# - gstreamer: the one that plays -- autoaudiosink picks gst-plugins-base's
#   alsasink, which plays through the SDP's ALSA-compatible libasound to
#   io-snd (and GStreamer falls back to a fake sink where there is no sound);
# - null: plays nothing and reports success (CANBERRA_DRIVER=null, tests);
# - no alsa driver of its own: the GStreamer driver already reaches the same
#   libasound, so there is one sound path to keep working, and the SDP has
#   no alsa.pc for libcanberra's configure; no oss (no /dev/dsp), no pulse
#   (PulseAudio is not ported), no udev (Linux);
# - no tdb lookup cache (optional; every lookup reads the theme directory),
#   no GTK 2 (not ported), no systemd units (canberra-boot needs udev anyway),
#   no lynx (it renders the README at build time), no gtk-doc rebuild.
CONF_ARGS_EXTRA=( --disable-static --with-builtin=dso
                  --enable-gstreamer --enable-null --disable-alsa --disable-oss
                  --disable-pulse --disable-udev --disable-tdb
                  --disable-gtk --enable-gtk3 --disable-lynx --disable-gtk-doc
                  --with-systemdsystemunitdir=no )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
