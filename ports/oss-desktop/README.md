# oss-desktop 2.0

> Complete desktop for QNX: session, applications, developer tools (meta package)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`oss-desktop-core`](../oss-desktop-core/) [`oss-desktop-theme`](../oss-desktop-theme/) [`oss-desktop-preferences`](../oss-desktop-preferences/) [`oss-desktop-utilities`](../oss-desktop-utilities/) [`oss-desktop-applications`](../oss-desktop-applications/) [`oss-desktop-developer`](../oss-desktop-developer/) [`oss-desktop-graphics`](../oss-desktop-graphics/) [`oss-desktop-extras`](../oss-desktop-extras/) [`oss-desktop-flutter`](../oss-desktop-flutter/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_oss_desktop`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `oss-desktop`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`oss-desktop`](https://openqnx.github.io/oss/package/x86_64/oss-desktop.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/oss-desktop.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add oss-desktop` (dependencies come along); one version: `apk add oss-desktop=<version>` | `apk del oss-desktop` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install oss-desktop` (dependencies first) | `oss-get remove oss-desktop` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-oss-desktop && /usr/local/bin/qnx-port-tests/test_oss_desktop    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del oss-desktop qnx-test-oss-desktop
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/oss-desktop.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/oss-desktop.list
rm var/lib/manual/oss-desktop.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild oss-desktop` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (318 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild oss-desktop-core oss-desktop-theme oss-desktop-preferences oss-desktop-utilities oss-desktop-applications oss-desktop-developer oss-desktop-graphics oss-desktop-extras oss-desktop-flutter
```

<details><summary>Full build chain (318)</summary>

[`7zip`](../7zip/) [`abiword`](../abiword/) [`ada`](../ada/) [`adwaita-fonts`](../adwaita-fonts/) [`adwaita-icon-theme`](../adwaita-icon-theme/) [`aom`](../aom/) [`aspell`](../aspell/) [`at-spi2-core`](../at-spi2-core/) [`avahi`](../avahi/) [`binutils`](../binutils/) [`boost`](../boost/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`chrony`](../chrony/) [`cmake`](../cmake/) [`cups`](../cups/) [`cups-browsed`](../cups-browsed/) [`cups-filters`](../cups-filters/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`dbus`](../dbus/) [`dbus-glib`](../dbus-glib/) [`dconf`](../dconf/) [`desktop-file-utils`](../desktop-file-utils/) [`enchant`](../enchant/) [`epiphany`](../epiphany/) [`evince`](../evince/) [`exiv2`](../exiv2/) [`exo`](../exo/) [`expat`](../expat/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`ffmpegthumbnailer`](../ffmpegthumbnailer/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`flutter-counter-example`](../flutter-counter-example/) [`flutter-engine`](../flutter-engine/) [`flutter-hmi-demo`](../flutter-hmi-demo/) [`font-cantarell`](../font-cantarell/) [`font-dejavu`](../font-dejavu/) [`font-hack`](../font-hack/) [`font-inconsolata`](../font-inconsolata/) [`font-inter`](../font-inter/) [`font-liberation`](../font-liberation/) [`font-noto-emoji`](../font-noto-emoji/) [`font-noto-sans-cjk`](../font-noto-sans-cjk/) [`font-util`](../font-util/) [`fontconfig`](../fontconfig/) [`fontenc`](../fontenc/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`garcon`](../garcon/) [`gcr`](../gcr/) [`gdb`](../gdb/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`geany`](../geany/) [`geany-plugins`](../geany-plugins/) [`gettext`](../gettext/) [`ghostscript`](../ghostscript/) [`giflib`](../giflib/) [`git`](../git/) [`glib`](../glib/) [`glib-networking`](../glib-networking/) [`gmp`](../gmp/) [`gnome-keyring`](../gnome-keyring/) [`gnumeric`](../gnumeric/) [`gnutls`](../gnutls/) [`gobject-introspection`](../gobject-introspection/) [`goffice`](../goffice/) [`graphene`](../graphene/) [`graphite2`](../graphite2/) [`gsettings-desktop-schemas`](../gsettings-desktop-schemas/) [`gspell`](../gspell/) [`gst-libav`](../gst-libav/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gst-plugins-good`](../gst-plugins-good/) [`gst-plugins-ugly`](../gst-plugins-ugly/) [`gstreamer`](../gstreamer/) [`gthumb`](../gthumb/) [`gtk-layer-shell`](../gtk-layer-shell/) [`gtk-vnc`](../gtk-vnc/) [`gtk3`](../gtk3/) [`gtk4`](../gtk4/) [`gtksourceview4`](../gtksourceview4/) [`harfbuzz`](../harfbuzz/) [`hicolor-icon-theme`](../hicolor-icon-theme/) [`highway`](../highway/) [`htop`](../htop/) [`hyphen`](../hyphen/) [`icu`](../icu/) [`intltool`](../intltool/) [`ippusbxd`](../ippusbxd/) [`iso-codes`](../iso-codes/) [`json-glib`](../json-glib/) [`labwc`](../labwc/) [`lame`](../lame/) [`lcms2`](../lcms2/) [`libarchive`](../libarchive/) [`libavif`](../libavif/) [`libcaca`](../libcaca/) [`libcanberra`](../libcanberra/) [`libcdio`](../libcdio/) [`libcupsfilters`](../libcupsfilters/) [`libdaemon`](../libdaemon/) [`libdazzle`](../libdazzle/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libepoxy`](../libepoxy/) [`libexif`](../libexif/) [`libffi`](../libffi/) [`libgcrypt`](../libgcrypt/) [`libgpg-error`](../libgpg-error/) [`libgsf`](../libgsf/) [`libhandy`](../libhandy/) [`libice`](../libice/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libinih`](../libinih/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libjxl`](../libjxl/) [`libmd`](../libmd/) [`libnice`](../libnice/) [`libnotify`](../libnotify/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpaper`](../libpaper/) [`libpng`](../libpng/) [`libportal`](../libportal/) [`libppd`](../libppd/) [`libproxy`](../libproxy/) [`libpsl`](../libpsl/) [`librsvg`](../librsvg/) [`libsecret`](../libsecret/) [`libsfdo`](../libsfdo/) [`libsm`](../libsm/) [`libsndfile`](../libsndfile/) [`libsoup`](../libsoup/) [`libspectre`](../libspectre/) [`libsrtp`](../libsrtp/) [`libtasn1`](../libtasn1/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libtool`](../libtool/) [`libunistring`](../libunistring/) [`libusb`](../libusb/) [`libuv`](../libuv/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcrypt`](../libxcrypt/) [`libxcursor`](../libxcursor/) [`libxcvt`](../libxcvt/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`libxfce4windowing`](../libxfce4windowing/) [`libxfixes`](../libxfixes/) [`libxfont2`](../libxfont2/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxkbfile`](../libxkbfile/) [`libxml2`](../libxml2/) [`libxmu`](../libxmu/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxshmfence`](../libxshmfence/) [`libxslt`](../libxslt/) [`libxt`](../libxt/) [`libxtst`](../libxtst/) [`libyaml`](../libyaml/) [`libyuv`](../libyuv/) [`linux-headers-input-codes`](../linux-headers-input-codes/) [`llvm`](../llvm/) [`lxde-icon-theme`](../lxde-icon-theme/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`make`](../make/) [`mate-calc`](../mate-calc/) [`mesa`](../mesa/) [`meson`](../meson/) [`mousepad`](../mousepad/) [`mpc`](../mpc/) [`mpfr`](../mpfr/) [`mpg123`](../mpg123/) [`msgpack-c`](../msgpack-c/) [`nano`](../nano/) [`native-toolchain`](../native-toolchain/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`ninja`](../ninja/) [`nodejs`](../nodejs/) [`npm`](../npm/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openh264`](../openh264/) [`openjpeg`](../openjpeg/) [`openpam`](../openpam/) [`openssh`](../openssh/) [`openssl`](../openssl/) [`opus`](../opus/) [`opusfile`](../opusfile/) [`orc`](../orc/) [`oss-desktop-applications`](../oss-desktop-applications/) [`oss-desktop-core`](../oss-desktop-core/) [`oss-desktop-developer`](../oss-desktop-developer/) [`oss-desktop-extras`](../oss-desktop-extras/) [`oss-desktop-flutter`](../oss-desktop-flutter/) [`oss-desktop-graphics`](../oss-desktop-graphics/) [`oss-desktop-preferences`](../oss-desktop-preferences/) [`oss-desktop-theme`](../oss-desktop-theme/) [`oss-desktop-utilities`](../oss-desktop-utilities/) [`oss-greeter`](../oss-greeter/) [`oss-network-plugin`](../oss-network-plugin/) [`oss-software`](../oss-software/) [`p11-kit`](../p11-kit/) [`pango`](../pango/) [`parole`](../parole/) [`pcre2`](../pcre2/) [`pdfio`](../pdfio/) [`perl`](../perl/) [`perl-error`](../perl-error/) [`pixman`](../pixman/) [`pkgconf`](../pkgconf/) [`poppler`](../poppler/) [`portaudio`](../portaudio/) [`pthread-stubs`](../pthread-stubs/) [`pygame`](../pygame/) [`python3`](../python3/) [`python3-distlib`](../python3-distlib/) [`python3-filelock`](../python3-filelock/) [`python3-packaging`](../python3-packaging/) [`python3-pip`](../python3-pip/) [`python3-platformdirs`](../python3-platformdirs/) [`python3-python-discovery`](../python3-python-discovery/) [`python3-setuptools`](../python3-setuptools/) [`python3-virtualenv`](../python3-virtualenv/) [`python3-wheel`](../python3-wheel/) [`qnx-flutter-wayland`](../qnx-flutter-wayland/) [`readline`](../readline/) [`rust`](../rust/) [`sdl2`](../sdl2/) [`sdl2-image`](../sdl2-image/) [`sdl2-mixer`](../sdl2-mixer/) [`sdl2-ttf`](../sdl2-ttf/) [`shared-mime-info`](../shared-mime-info/) [`simdjson`](../simdjson/) [`simdutf`](../simdutf/) [`speex`](../speex/) [`speexdsp`](../speexdsp/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`sudo`](../sudo/) [`svt-av1`](../svt-av1/) [`swaybg`](../swaybg/) [`swayidle`](../swayidle/) [`swaylock`](../swaylock/) [`taglib`](../taglib/) [`thunar`](../thunar/) [`tumbler`](../tumbler/) [`tzdata`](../tzdata/) [`usrsctp`](../usrsctp/) [`vte`](../vte/) [`wavpack`](../wavpack/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`webkitgtk`](../webkitgtk/) [`webrtc`](../webrtc/) [`webrtc-screencast`](../webrtc-screencast/) [`wlr-protocols`](../wlr-protocols/) [`wlroots`](../wlroots/) [`woff2`](../woff2/) [`wv`](../wv/) [`x264`](../x264/) [`x265`](../x265/) [`xarchiver`](../xarchiver/) [`xcb-proto`](../xcb-proto/) [`xdg-user-dirs`](../xdg-user-dirs/) [`xdg-utils`](../xdg-utils/) [`xfce4-alsa-plugin`](../xfce4-alsa-plugin/) [`xfce4-appfinder`](../xfce4-appfinder/) [`xfce4-cpugraph-plugin`](../xfce4-cpugraph-plugin/) [`xfce4-genmon-plugin`](../xfce4-genmon-plugin/) [`xfce4-notifyd`](../xfce4-notifyd/) [`xfce4-panel`](../xfce4-panel/) [`xfce4-screenshooter`](../xfce4-screenshooter/) [`xfce4-session`](../xfce4-session/) [`xfce4-settings`](../xfce4-settings/) [`xfce4-taskmanager`](../xfce4-taskmanager/) [`xfce4-terminal`](../xfce4-terminal/) [`xfconf`](../xfconf/) [`xfdesktop`](../xfdesktop/) [`xkbcomp`](../xkbcomp/) [`xkeyboard-config`](../xkeyboard-config/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xwayland`](../xwayland/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zip`](../zip/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/oss-desktop/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/oss-desktop; B=build/$QNX_ARCH/oss-desktop; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/share/oss-desktop"
  { cat "$S/share/oss-desktop/oss-desktop.list.in"; printf '%s\n' $RUNTIME_DEPS; } > "$STAGE$PREFIX/share/oss-desktop/oss-desktop.list"
  chmod 644 "$STAGE$PREFIX/share/oss-desktop/oss-desktop.list"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- oss-desktop: the whole desktop with one command, "apk add oss-desktop" (until 1.0 this meta package was qnx-desktop, and oss-desktop was the session alone: that is oss-desktop-core now) -- a session like Raspberry Pi OS' on QNX Screen, from the ported components. Like rpd-wayland-all there, it is only the sum of the groups below, each a meta package of its own that can be installed alone (a board short of space takes oss-desktop-core and oss-desktop-theme: the session and its look): oss-desktop-core          the session: labwc, Xfce panel/session/settings, Thunar, terminal, D-Bus; the boot entry oss-desktop-start oss-desktop-theme         icon themes, fonts (CJK, emoji) oss-desktop-preferences   printing, service discovery, time oss-desktop-utilities     editor, image viewer, calculator, archives oss-desktop-applications  web browser, media players oss-desktop-developer     compiler, CMake, Python, Git, GDB, Node.js oss-desktop-graphics      GStreamer plugin sets, FFmpeg, Mesa oss-desktop-extras        desktop in a browser, VNC viewer, SSH, sudo oss-desktop-flutter       Flutter engine, Wayland embedder, sample applications What QNX itself must provide (Screen with the board's graphics support, input, network, a writable /data) is not a package: the board image carries it. To add when written (not in ports/ yet): oss-desktop-pi            board tools: vcgencmd/pinctrl counterparts, a configuration tool, panel temperature/voltage
- The package must hold a file to exist (qnxpkg writes no package for an empty file list): the member list, share/oss-desktop/oss-desktop.list -- the header from files/ and one member per line, written from RUNTIME_DEPS so that the list on the target is what the package depends on.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH oss-desktop`.

### 5. What it installs

1 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/oss-desktop` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa oss-desktop
ls dists/8.0/*/ | grep '^oss-desktop-'
```

This writes `oss-desktop-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add oss-desktop
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/oss-desktop-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/oss-desktop-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_oss_desktop`](../../tests/src/) links oss-desktop the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-oss-desktop`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-oss-desktop
/usr/local/bin/qnx-port-tests/test_oss_desktop
```

```
== oss-desktop ==
  ok   ...
PASS oss-desktop
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_oss_desktop` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_oss_desktop`](../../tests/src/) -- a program linked against oss-desktop the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - oss-desktop lists its 9 groups
   - apk: oss-desktop is installed
   - …: … loads (ldd)
   - …: … is executable
   - …: … is there
   - …: python3 imports …
   - apk: oss-desktop-… and its … members are installed
   - all members listed (…)
   - sh -n …
   - oss-desktop-start is executable
   - oss-desktop-start --help names --install-hook and --check
   - rc.local.sample calls oss-desktop-start

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-applications 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-applications-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-core 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-core-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-extras 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-extras-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-preferences-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-theme 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-theme-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-utilities 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-utilities-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-graphics 2.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-graphics-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-developer 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-developer-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-flutter 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-flutter-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-preferences-2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-applications 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-applications-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-core 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-core-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-extras 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-extras-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-preferences-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-theme 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-theme-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-utilities 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-utilities-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-graphics 2.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-graphics-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-developer 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-developer-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-flutter 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-flutter-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-preferences-2.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add oss-desktop=<version>`), sources in `ported/oss-desktop/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates oss-desktop`; port one with `scripts/port-update oss-desktop`.

<details><summary>recipe.sh</summary>

```bash
# oss-desktop: the whole desktop with one command, "apk add oss-desktop" (until
# 1.0 this meta package was qnx-desktop, and oss-desktop was the session alone:
# that is oss-desktop-core now) --
# a session like Raspberry Pi OS' on QNX Screen, from the ported components.
# Like rpd-wayland-all there, it is only the sum of the groups below, each a
# meta package of its own that can be installed alone (a board short of space
# takes oss-desktop-core and oss-desktop-theme: the session and its look):
#   oss-desktop-core          the session: labwc, Xfce panel/session/settings,
#                             Thunar, terminal, D-Bus; the boot entry
#                             oss-desktop-start
#   oss-desktop-theme         icon themes, fonts (CJK, emoji)
#   oss-desktop-preferences   printing, service discovery, time
#   oss-desktop-utilities     editor, image viewer, calculator, archives
#   oss-desktop-applications  web browser, media players
#   oss-desktop-developer     compiler, CMake, Python, Git, GDB, Node.js
#   oss-desktop-graphics      GStreamer plugin sets, FFmpeg, Mesa
#   oss-desktop-extras        desktop in a browser, VNC viewer, SSH, sudo
#   oss-desktop-flutter       Flutter engine, Wayland embedder, sample applications
# What QNX itself must provide (Screen with the board's graphics support,
# input, network, a writable /data) is not a package: the board image carries it.
#
# To add when written (not in ports/ yet):
#   oss-desktop-pi            board tools: vcgencmd/pinctrl counterparts, a
#                             configuration tool, panel temperature/voltage
VERSION=2.0
DEPS="oss-desktop-core oss-desktop-theme oss-desktop-preferences oss-desktop-utilities oss-desktop-applications oss-desktop-developer oss-desktop-graphics oss-desktop-extras oss-desktop-flutter"
RUNTIME_DEPS="oss-desktop-core oss-desktop-theme oss-desktop-preferences oss-desktop-utilities oss-desktop-applications oss-desktop-developer oss-desktop-graphics oss-desktop-extras oss-desktop-flutter"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/oss-desktop/files/." "$SRCROOT/"; }
do_build() { :; }
# The package must hold a file to exist (qnxpkg writes no package for an empty
# file list): the member list, share/oss-desktop/oss-desktop.list -- the header
# from files/ and one member per line, written from RUNTIME_DEPS so that the
# list on the target is what the package depends on.
do_install() {
  install -d "$STAGE$PREFIX/share/oss-desktop"
  { cat "$S/share/oss-desktop/oss-desktop.list.in"; printf '%s\n' $RUNTIME_DEPS; } > "$STAGE$PREFIX/share/oss-desktop/oss-desktop.list"
  chmod 644 "$STAGE$PREFIX/share/oss-desktop/oss-desktop.list"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
