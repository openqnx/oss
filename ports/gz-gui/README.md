# gz-gui 10.2.0

> Gazebo GUI: Qt Quick application framework and GUI plugins for Gazebo tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/gazebosim/gz-gui.git (tag `gz-gui10_10.2.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`gz-cmake`](../gz-cmake/) [`gz-utils`](../gz-utils/) [`gz-math`](../gz-math/) [`gz-common`](../gz-common/) [`gz-plugin`](../gz-plugin/) [`gz-msgs`](../gz-msgs/) [`gz-transport`](../gz-transport/) [`gz-rendering`](../gz-rendering/) [`protobuf`](../protobuf/) [`tinyxml2`](../tinyxml2/) [`qt6`](../qt6/) |
| Run-time dependencies | [`abseil`](../abseil/) [`fmt`](../fmt/) [`gz-common`](../gz-common/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-plugin`](../gz-plugin/) [`gz-rendering`](../gz-rendering/) [`gz-transport`](../gz-transport/) [`gz-utils`](../gz-utils/) [`libuuid`](../libuuid/) [`protobuf`](../protobuf/) [`qt6`](../qt6/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gz_gui`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gz-gui` (programs, shared libraries, run-time data) and `gz-gui-dev` (headers, pkg-config/CMake files, static libraries; needs `gz-gui`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gz-gui`](https://openqnx.github.io/oss/package/x86_64/gz-gui.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-gui.html)) · [`gz-gui-dev`](https://openqnx.github.io/oss/package/x86_64/gz-gui-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gz-gui-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gz-gui` (dependencies come along); one version: `apk add gz-gui=<version>` | `apk del gz-gui` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gz-gui` (dependencies first) | `oss-get remove gz-gui` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gz-gui-dev` the same way, by its own name (`apk add gz-gui-dev`, `oss-get install gz-gui-dev`, by hand with its own file and list `gz-gui-dev.list`); remove it before `gz-gui`, which it needs.

```sh
# on the QNX target, as root
apk add gz-gui gz-gui-dev
apk add qnx-test-gz-gui && /usr/local/bin/qnx-port-tests/test_gz_gui    # its on-target test, from tests-8.0.6-<arch>-g
apk del gz-gui gz-gui-dev qnx-test-gz-gui
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gz-gui.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gz-gui.list
rm var/lib/manual/gz-gui.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gz-gui` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (124 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport gz-rendering protobuf tinyxml2 qt6
```

<details><summary>Full build chain (124)</summary>

[`abseil`](../abseil/) [`aom`](../aom/) [`assimp`](../assimp/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`cli11`](../cli11/) [`cppzmq`](../cppzmq/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`double-conversion`](../double-conversion/) [`e2fsprogs`](../e2fsprogs/) [`eigen`](../eigen/) [`expat`](../expat/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fmt`](../fmt/) [`fontconfig`](../fontconfig/) [`freeimage`](../freeimage/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdal`](../gdal/) [`gdbm`](../gdbm/) [`geos`](../geos/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`gz-cmake`](../gz-cmake/) [`gz-common`](../gz-common/) [`gz-math`](../gz-math/) [`gz-msgs`](../gz-msgs/) [`gz-plugin`](../gz-plugin/) [`gz-rendering`](../gz-rendering/) [`gz-transport`](../gz-transport/) [`gz-utils`](../gz-utils/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`json-c`](../json-c/) [`krb5`](../krb5/) [`lame`](../lame/) [`libarchive`](../libarchive/) [`libdeflate`](../libdeflate/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libnice`](../libnice/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libsodium`](../libsodium/) [`libsrtp`](../libsrtp/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`libxslt`](../libxslt/) [`libzmq`](../libzmq/) [`llvm`](../llvm/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`mariadb-connector-c`](../mariadb-connector-c/) [`mesa`](../mesa/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`ogre-next`](../ogre-next/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`portaudio`](../portaudio/) [`postgresql`](../postgresql/) [`proj`](../proj/) [`protobuf`](../protobuf/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`qt6`](../qt6/) [`rapidjson`](../rapidjson/) [`readline`](../readline/) [`spdlog`](../spdlog/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`svt-av1`](../svt-av1/) [`tinyxml2`](../tinyxml2/) [`usrsctp`](../usrsctp/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b gz-gui10_10.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/gazebosim/gz-gui.git src/gz-gui
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gz-gui < ports/gz-gui/patches/0001-gles-fallback-texture.patch
```

**[`0001-gles-fallback-texture.patch`](patches/0001-gles-fallback-texture.patch)** — Use GL_UNSIGNED_BYTE for the fallback texture where OpenGL ES lacks GL_UNSIGNED_INT_8_8_8_8_REV.

> MinimalScene's slow fallback path uploads the camera image (PF_R8G8B8A8:
> bytes R, G, B, A) with glTexSubImage2D(GL_RGBA, GL_UNSIGNED_INT_8_8_8_8_REV),
> a desktop OpenGL type. Qt on QNX is built for OpenGL ES (the SDP's EGL and
> GLES), whose headers do not define it, so the file does not compile. With
> GL_RGBA the _REV packed type means bytes R, G, B, A in memory on a
> little-endian CPU, which is what GL_UNSIGNED_BYTE means everywhere: use that
> where the packed type is not defined (both QNX targets are little-endian).
> The qnx-ports fork of gz-gui makes the same replacement unconditionally.

Touches: `src/plugins/minimal_scene/EngineToQtInterface.cc` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/gz-gui -B build/$QNX_ARCH/gz-gui -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_DOCS=OFF
cmake --build build/$QNX_ARCH/gz-gui -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/gz-gui
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gz-gui: Gazebo's Qt Quick GUI framework -- the application and main window, the plugin system for GUI panels and the stock plugins (minimal 3D scene, image display, topic echo/viewer, key publisher, grid, teleop, plotting, world control and stats, ...). Built on this tree's Qt 6 (Jetty is the first Gazebo series on Qt 6). The 3D scene plugins render through gz-rendering's engine plugins.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gz-gui`.

### 5. What it installs

55 files under `/usr/local`: 3 shared-library entries, 18 headers.

```
/usr/local/lib/libgz-gui.so
/usr/local/lib/libgz-gui.so.10
/usr/local/lib/libgz-gui.so.10.2.0
```

The complete list is `stage/<arch>/.manifest/gz-gui` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gz-gui
ls dists/8.0/*/ | grep '^gz-gui-'
```

This writes `gz-gui-<ver>-r0.tar.gz` (run time) and `gz-gui-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gz-gui
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gz-gui-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gz-gui-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gz_gui`](../../tests/src/) links gz-gui the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gz-gui`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gz-gui
/usr/local/bin/qnx-port-tests/test_gz_gui
```

```
== gz-gui ==
  ok   ...
PASS gz-gui
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gz_gui` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gz_gui`](../../tests/src/) -- a program linked against gz-gui the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - convert Color -> QColor -> Color
   - convert QColor -> Color -> QColor
   - convert Vector2d <-> QPointF
   - convert Vector3d <-> QVector3D
   - convert QMouseEvent (press, right button, shift)
   - convert QKeyEvent (press, escape)
   - humanReadable
   - no application before construction
   - Application: QGuiApplication and QML engine
   - LoadPlugin / RemovePlugin of a missing plugin fail
   - LoadPlugin(Publisher) (PluginAdded signal)
   - PluginByName / CardItem
   - RemovePlugin
   - no application after destruction

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/gz-gui-10.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gz-gui-10.2.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gz-gui-10.2.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/gz-gui-10.2.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/gz-gui-10.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gz-gui-10.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gz-gui-10.2.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gz-gui 10.2.0-r3 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/gz-gui-10.2.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **10.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gz-gui=<version>`), sources in `ported/gz-gui/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gz-gui`; port one with `scripts/port-update gz-gui`.

<details><summary>recipe.sh</summary>

```bash
# gz-gui: Gazebo's Qt Quick GUI framework -- the application and main window,
# the plugin system for GUI panels and the stock plugins (minimal 3D scene,
# image display, topic echo/viewer, key publisher, grid, teleop, plotting,
# world control and stats, ...). Built on this tree's Qt 6 (Jetty is the
# first Gazebo series on Qt 6). The 3D scene plugins render through
# gz-rendering's engine plugins.
VERSION=10.2.0; GIT=https://github.com/gazebosim/gz-gui.git; REF=gz-gui10_10.2.0
DEPS="gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport gz-rendering protobuf tinyxml2 qt6"
CMAKE_ARGS_EXTRA=( -DBUILD_DOCS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
