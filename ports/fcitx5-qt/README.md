# fcitx5-qt 5.1.17

> Qt 6 input method plugin of fcitx5, its Qt D-Bus client and widget libraries, and the add-on configuration wrapper

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/fcitx/fcitx5-qt.git (tag `5.1.17`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`qt6`](../qt6/) [`qt6-wayland`](../qt6-wayland/) [`wayland`](../wayland/) [`fcitx5`](../fcitx5/) [`libxkbcommon`](../libxkbcommon/) [`gettext`](../gettext/) [`extra-cmake-modules`](../extra-cmake-modules/) |
| Run-time dependencies | [`fcitx5`](../fcitx5/) [`libxkbcommon`](../libxkbcommon/) [`qt6`](../qt6/) [`qt6-wayland`](../qt6-wayland/) [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fcitx5_qt`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fcitx5-qt` (programs, shared libraries, run-time data) and `fcitx5-qt-dev` (headers, pkg-config/CMake files, static libraries; needs `fcitx5-qt`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fcitx5-qt`](https://openqnx.github.io/oss/package/x86_64/fcitx5-qt.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcitx5-qt.html)) · [`fcitx5-qt-dev`](https://openqnx.github.io/oss/package/x86_64/fcitx5-qt-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcitx5-qt-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fcitx5-qt` (dependencies come along); one version: `apk add fcitx5-qt=<version>` | `apk del fcitx5-qt` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fcitx5-qt` (dependencies first) | `oss-get remove fcitx5-qt` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fcitx5-qt-dev` the same way, by its own name (`apk add fcitx5-qt-dev`, `oss-get install fcitx5-qt-dev`, by hand with its own file and list `fcitx5-qt-dev.list`); remove it before `fcitx5-qt`, which it needs.

```sh
# on the QNX target, as root
apk add fcitx5-qt fcitx5-qt-dev
apk add qnx-test-fcitx5-qt && /usr/local/bin/qnx-port-tests/test_fcitx5_qt    # its on-target test, from tests-8.0.6-<arch>
apk del fcitx5-qt fcitx5-qt-dev qnx-test-fcitx5-qt
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fcitx5-qt.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fcitx5-qt.list
rm var/lib/manual/fcitx5-qt.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fcitx5-qt` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (114 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild qt6 qt6-wayland wayland fcitx5 libxkbcommon gettext extra-cmake-modules
```

<details><summary>Full build chain (114)</summary>

[`aom`](../aom/) [`aspell`](../aspell/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`dbus`](../dbus/) [`double-conversion`](../double-conversion/) [`e2fsprogs`](../e2fsprogs/) [`enchant`](../enchant/) [`expat`](../expat/) [`extra-cmake-modules`](../extra-cmake-modules/) [`fcitx5`](../fcitx5/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`iso-codes`](../iso-codes/) [`krb5`](../krb5/) [`lame`](../lame/) [`libarchive`](../libarchive/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libnice`](../libnice/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpng`](../libpng/) [`librsvg`](../librsvg/) [`libsndfile`](../libsndfile/) [`libsrtp`](../libsrtp/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libuv`](../libuv/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxkbcommon-x11`](../libxkbcommon-x11/) [`libxkbfile`](../libxkbfile/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`mariadb-connector-c`](../mariadb-connector-c/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`nlohmann_json`](../nlohmann_json/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`portaudio`](../portaudio/) [`postgresql`](../postgresql/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`qt6`](../qt6/) [`qt6-wayland`](../qt6-wayland/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`svt-av1`](../svt-av1/) [`usrsctp`](../usrsctp/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-imdkit`](../xcb-imdkit/) [`xcb-proto`](../xcb-proto/) [`xcb-util`](../xcb-util/) [`xcb-util-keysyms`](../xcb-util-keysyms/) [`xcb-util-wm`](../xcb-util-wm/) [`xkeyboard-config`](../xkeyboard-config/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 5.1.17 --recurse-submodules --shallow-submodules \
    https://github.com/fcitx/fcitx5-qt.git src/fcitx5-qt
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/fcitx5-qt -B build/$QNX_ARCH/fcitx5-qt -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DENABLE_QT4=OFF \
      -DENABLE_QT5=OFF \
      -DENABLE_QT6=ON \
      -DENABLE_X11=OFF \
      -DCMAKE_INSTALL_QT6PLUGINDIR=$PREFIX/plugins \
      -DQT_HOST_PATH=$WS/hosttools/qt6-$_QT_VER \
      -DQT_HOST_PATH_CMAKE_DIR=$WS/hosttools/qt6-$_QT_VER/lib/cmake
cmake --build build/$QNX_ARCH/fcitx5-qt -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/fcitx5-qt
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fcitx5-qt: fcitx5's input method plugin for Qt 6 (QT_IM_MODULE=fcitx) with the libraries it is built on (libFcitx5Qt6DBusAddons, the Qt client of fcitx5's D-Bus front end; libFcitx5Qt6WidgetsAddons, widgets for add-on configuration) and the wrapper that shows an add-on's Qt configuration window (fcitx5-qt6-gui-wrapper, with the quick phrase editor). With the plugin a Qt program talks to fcitx5 itself and draws the candidate window in its own process; without it a Qt program on Wayland reaches fcitx5 through the compositor (text-input-v3).
- qt6-wayland: the candidate window is placed through Qt Wayland's client library (ENABLE_QT6_WAYLAND_WORKAROUND, on by default). fcitx5: libFcitx5Utils and its CMake macros. extra-cmake-modules: build time only.
- The Qt version ports/qt6 builds: its host tools (moc, uic, rcc, qdbusxml2cpp) are in hosttools/qt6-<version>.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fcitx5-qt`.

### 5. What it installs

48 files under `/usr/local`: 6 shared-library entries, 1 programs, 14 headers.

```
/usr/local/lib/libFcitx5Qt6DBusAddons.so
/usr/local/lib/libFcitx5Qt6DBusAddons.so.1
/usr/local/lib/libFcitx5Qt6DBusAddons.so.5.1.17
/usr/local/lib/libFcitx5Qt6WidgetsAddons.so
/usr/local/lib/libFcitx5Qt6WidgetsAddons.so.2
/usr/local/lib/libFcitx5Qt6WidgetsAddons.so.5.1.17
/usr/local/bin/fcitx5-qt6-immodule-probing
```

The complete list is `stage/<arch>/.manifest/fcitx5-qt` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fcitx5-qt
ls dists/8.0/*/ | grep '^fcitx5-qt-'
```

This writes `fcitx5-qt-<ver>-r0.tar.gz` (run time) and `fcitx5-qt-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fcitx5-qt
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fcitx5-qt-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fcitx5-qt-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fcitx5_qt`](../../tests/src/) links fcitx5-qt the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fcitx5-qt`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fcitx5-qt
/usr/local/bin/qnx-port-tests/test_fcitx5_qt
```

```
== fcitx5-qt ==
  ok   ...
PASS fcitx5-qt
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fcitx5_qt` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fcitx5_qt`](../../tests/src/) -- a program linked against fcitx5-qt the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the platform input context plugin is installed in plugins/platforminputcontexts
   - its metadata names the keys fcitx and fcitx5
   - it is a platform input context factory plugin
   - Qt loads the plugin
   - temporary directory
   - a private session bus is up
   - connected to it
   - the watcher: fcitx5 is not available yet
   - fcitx5 starts (D-Bus front end only, no display)
   - with the keyboard active the key a is not taken
   - Control+space is taken (the trigger key)
   - hangul takes the key r

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-qt 5.1.17-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-qt-5.1.17-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-qt 5.1.17-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-qt-5.1.17-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-qt 5.1.17-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-qt-5.1.17-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-qt 5.1.17-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-qt-5.1.17-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-qt 5.1.17-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-qt-5.1.17-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-qt 5.1.17-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-qt-5.1.17-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.1.17**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fcitx5-qt=<version>`), sources in `ported/fcitx5-qt/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fcitx5-qt`; port one with `scripts/port-update fcitx5-qt`.

<details><summary>recipe.sh</summary>

```bash
# fcitx5-qt: fcitx5's input method plugin for Qt 6 (QT_IM_MODULE=fcitx) with
# the libraries it is built on (libFcitx5Qt6DBusAddons, the Qt client of
# fcitx5's D-Bus front end; libFcitx5Qt6WidgetsAddons, widgets for add-on
# configuration) and the wrapper that shows an add-on's Qt configuration
# window (fcitx5-qt6-gui-wrapper, with the quick phrase editor). With the
# plugin a Qt program talks to fcitx5 itself and draws the candidate window
# in its own process; without it a Qt program on Wayland reaches fcitx5
# through the compositor (text-input-v3).
VERSION=5.1.17; GIT=https://github.com/fcitx/fcitx5-qt.git; REF=5.1.17
# qt6-wayland: the candidate window is placed through Qt Wayland's client
# library (ENABLE_QT6_WAYLAND_WORKAROUND, on by default). fcitx5: libFcitx5Utils
# and its CMake macros. extra-cmake-modules: build time only.
DEPS="qt6 qt6-wayland wayland fcitx5 libxkbcommon gettext extra-cmake-modules"
BUILDSYS=cmake
# The Qt version ports/qt6 builds: its host tools (moc, uic, rcc,
# qdbusxml2cpp) are in hosttools/qt6-<version>.
_QT_VER=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/qt6/recipe.sh")
CMAKE_ARGS_EXTRA=(
  # Qt 6 only: there is no Qt 4 or Qt 5 here.
  -DENABLE_QT4=OFF -DENABLE_QT5=OFF -DENABLE_QT6=ON
  # The X11 part is for Qt's xcb platform plugin, which ports/qt6 does not
  # build (-no-xcb): Qt programs here run on Wayland or on QNX Screen.
  -DENABLE_X11=OFF
  # The plugin directory is asked from qmake -- in a cross build the host
  # Qt's qmake, which answers with the host Qt's own directory. The target's:
  -DCMAKE_INSTALL_QT6PLUGINDIR=$PREFIX/plugins
  # The host tools, as scripts/lib/qt6-module.sh names them.
  -DQT_HOST_PATH=$WS/hosttools/qt6-$_QT_VER -DQT_HOST_PATH_CMAKE_DIR=$WS/hosttools/qt6-$_QT_VER/lib/cmake )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
