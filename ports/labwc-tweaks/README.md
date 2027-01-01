# labwc-tweaks 0.3.0

> Qt 6 settings dialog for the labwc compositor

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/labwc/labwc-tweaks.git (tag `0.3.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`qt6`](../qt6/) [`glib`](../glib/) [`libxml2`](../libxml2/) [`gettext`](../gettext/) |
| Run-time dependencies | [`gettext`](../gettext/) [`glib`](../glib/) [`libxml2`](../libxml2/) [`qt6`](../qt6/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_labwc_tweaks`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `labwc-tweaks`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`labwc-tweaks`](https://openqnx.github.io/oss/package/x86_64/labwc-tweaks.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/labwc-tweaks.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add labwc-tweaks` (dependencies come along); one version: `apk add labwc-tweaks=<version>` | `apk del labwc-tweaks` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install labwc-tweaks` (dependencies first) | `oss-get remove labwc-tweaks` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-labwc-tweaks && /usr/local/bin/qnx-port-tests/test_labwc_tweaks    # its on-target test, from tests-8.0.6-<arch>-l
apk del labwc-tweaks qnx-test-labwc-tweaks
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/labwc-tweaks.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/labwc-tweaks.list
rm var/lib/manual/labwc-tweaks.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild labwc-tweaks` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (95 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild qt6 glib libxml2 gettext
```

<details><summary>Full build chain (95)</summary>

[`aom`](../aom/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`double-conversion`](../double-conversion/) [`e2fsprogs`](../e2fsprogs/) [`expat`](../expat/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`krb5`](../krb5/) [`lame`](../lame/) [`libarchive`](../libarchive/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libnice`](../libnice/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libsrtp`](../libsrtp/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`mariadb-connector-c`](../mariadb-connector-c/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`portaudio`](../portaudio/) [`postgresql`](../postgresql/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`qt6`](../qt6/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`svt-av1`](../svt-av1/) [`usrsctp`](../usrsctp/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.3.0 --recurse-submodules --shallow-submodules \
    https://github.com/labwc/labwc-tweaks.git src/labwc-tweaks
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/labwc-tweaks -B build/$QNX_ARCH/labwc-tweaks -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DQT_HOST_PATH="$WS/hosttools/qt6-$QT_VER" \
      -DQT_HOST_PATH_CMAKE_DIR="$WS/hosttools/qt6-$QT_VER/lib/cmake"
cmake --build build/$QNX_ARCH/labwc-tweaks -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/labwc-tweaks
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- labwc-tweaks: a Qt 6 settings dialog for the labwc Wayland compositor. It edits ~/.config/labwc/rc.xml and environment (theme, corner radius, icon and cursor theme, focus and placement behaviour, mouse and keyboard layout, key and mouse bindings, workspaces, window switcher, window rules) and asks the running labwc to reload them ("labwc -r").
- glib: string and file helpers (it brings libintl, gettext). libxml2: reads and writes rc.xml.
- labwc: what it configures and reloads. The theme and icon lists are read from share/themes and share/icons.
- QT_HOST_PATH: the translations are compiled by the build machine's lrelease (Qt6LinguistTools is a host-side package; the staged Qt is the target's).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH labwc-tweaks`.

### 5. What it installs

46 files under `/usr/local`, 1 programs.

```
/usr/local/bin/labwc-tweaks
```

The complete list is `stage/<arch>/.manifest/labwc-tweaks` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa labwc-tweaks
ls dists/8.0/*/ | grep '^labwc-tweaks-'
```

This writes `labwc-tweaks-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add labwc-tweaks
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/labwc-tweaks-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/labwc-tweaks-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_labwc_tweaks`](../../tests/src/) links labwc-tweaks the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-labwc-tweaks`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-labwc-tweaks
/usr/local/bin/qnx-port-tests/test_labwc_tweaks
```

```
== labwc-tweaks ==
  ok   ...
PASS labwc-tweaks
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_labwc_tweaks` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_labwc_tweaks`](../../tests/src/) -- a program linked against labwc-tweaks the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - bin/labwc-tweaks installed
   - desktop entry: Exec=labwc-tweaks
   - desktop entry has translated names
   - icon installed
   - AppStream file installed
   - compiled translations installed (… .qm files)
   - runs on the offscreen platform with no configuration
   - created the configuration directory
   - wrote a basic rc.xml
   - rc.xml is well-formed (xmllint)
   - runs on an existing rc.xml
   - rc.xml is unchanged without Apply
   - malformed rc.xml: no crash (exit …)
   - malformed rc.xml: the load error is reported

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | labwc-tweaks 0.3.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/labwc-tweaks-0.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | labwc-tweaks 0.3.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/labwc-tweaks-0.3.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | labwc-tweaks 0.3.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/labwc-tweaks-0.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | labwc-tweaks 0.3.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/labwc-tweaks-0.3.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.3.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add labwc-tweaks=<version>`), sources in `ported/labwc-tweaks/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates labwc-tweaks`; port one with `scripts/port-update labwc-tweaks`.

<details><summary>recipe.sh</summary>

```bash
# labwc-tweaks: a Qt 6 settings dialog for the labwc Wayland compositor. It
# edits ~/.config/labwc/rc.xml and environment (theme, corner radius, icon and
# cursor theme, focus and placement behaviour, mouse and keyboard layout,
# key and mouse bindings, workspaces, window switcher, window rules) and asks
# the running labwc to reload them ("labwc -r").
VERSION=0.3.0; GIT=https://github.com/labwc/labwc-tweaks.git; REF=0.3.0
# glib: string and file helpers (it brings libintl, gettext). libxml2: reads
# and writes rc.xml.
DEPS="qt6 glib libxml2 gettext"
# labwc: what it configures and reloads. The theme and icon lists are read
# from share/themes and share/icons.
RUNTIME_DEPS="labwc hicolor-icon-theme adwaita-icon-theme"
QT_VER=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/qt6/recipe.sh")
# QT_HOST_PATH: the translations are compiled by the build machine's lrelease
# (Qt6LinguistTools is a host-side package; the staged Qt is the target's).
CMAKE_ARGS_EXTRA=(
  -DQT_HOST_PATH="$WS/hosttools/qt6-$QT_VER"
  -DQT_HOST_PATH_CMAKE_DIR="$WS/hosttools/qt6-$QT_VER/lib/cmake"
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
