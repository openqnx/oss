# gst-plugins-good 1.28.10

> Well-supported GStreamer plugins under preferred licenses (good set)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`gst-plugins-base`](../gst-plugins-base/) [`flac`](../flac/) [`libpng`](../libpng/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libvpx`](../libvpx/) [`lame`](../lame/) [`zlib`](../zlib/) [`cairo`](../cairo/) [`libsoup`](../libsoup/) [`gdk-pixbuf`](../gdk-pixbuf/) [`bzip2`](../bzip2/) [`gtk3`](../gtk3/) [`taglib`](../taglib/) [`mpg123`](../mpg123/) [`libcaca`](../libcaca/) [`speex`](../speex/) [`wavpack`](../wavpack/) |
| Run-time dependencies | [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`flac`](../flac/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`gtk3`](../gtk3/) [`lame`](../lame/) [`libcaca`](../libcaca/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libvpx`](../libvpx/) [`mpg123`](../mpg123/) [`orc`](../orc/) [`speex`](../speex/) [`taglib`](../taglib/) [`wavpack`](../wavpack/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gst_plugins_good`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gst-plugins-good` (programs, shared libraries, run-time data) and `gst-plugins-good-dev` (headers, pkg-config/CMake files, static libraries; needs `gst-plugins-good`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gst-plugins-good`](https://openqnx.github.io/oss/package/x86_64/gst-plugins-good.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gst-plugins-good.html)) · [`gst-plugins-good-dev`](https://openqnx.github.io/oss/package/x86_64/gst-plugins-good-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gst-plugins-good-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gst-plugins-good` (dependencies come along); one version: `apk add gst-plugins-good=<version>` | `apk del gst-plugins-good` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gst-plugins-good` (dependencies first) | `oss-get remove gst-plugins-good` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gst-plugins-good-dev` the same way, by its own name (`apk add gst-plugins-good-dev`, `oss-get install gst-plugins-good-dev`, by hand with its own file and list `gst-plugins-good-dev.list`); remove it before `gst-plugins-good`, which it needs.

```sh
# on the QNX target, as root
apk add gst-plugins-good gst-plugins-good-dev
apk add qnx-test-gst-plugins-good && /usr/local/bin/qnx-port-tests/test_gst_plugins_good    # its on-target test, from tests-8.0.6-<arch>-g
apk del gst-plugins-good gst-plugins-good-dev qnx-test-gst-plugins-good
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gst-plugins-good.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gst-plugins-good.list
rm var/lib/manual/gst-plugins-good.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gst-plugins-good` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (78 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gst-plugins-base flac libpng libjpeg-turbo libvpx lame zlib cairo libsoup gdk-pixbuf bzip2 gtk3 taglib mpg123 libcaca speex wavpack
```

<details><summary>Full build chain (78)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`expat`](../expat/) [`flac`](../flac/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`lame`](../lame/) [`libcaca`](../libcaca/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libpsl`](../libpsl/) [`libsoup`](../libsoup/) [`libtheora`](../libtheora/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`speex`](../speex/) [`speexdsp`](../speexdsp/) [`sqlite`](../sqlite/) [`taglib`](../taglib/) [`wavpack`](../wavpack/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

The project lives in the `subprojects/gst-plugins-good/` subdirectory of the repository.

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/gst-plugins-good src/gst-plugins-good/subprojects/gst-plugins-good \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dtests=disabled \
      -Dexamples=disabled \
      -Ddoc=disabled \
      -Dnls=enabled \
      -Dflac=enabled \
      -Dpng=enabled \
      -Djpeg=enabled \
      -Dvpx=enabled \
      -Dlame=enabled \
      -Dy4m=enabled \
      -Dcairo=enabled \
      -Dsoup=enabled \
      -Dgdk-pixbuf=enabled \
      -Dbz2=enabled \
      -Dgtk3=enabled \
      -Dtaglib=enabled \
      -Dmpg123=enabled \
      -Dlibcaca=enabled \
      -Dspeex=enabled \
      -Dwavpack=enabled \
      -Dv4l2=disabled \
      -Doss=disabled \
      -Doss4=disabled \
      -Dpulse=disabled \
      -Djack=disabled \
      -Dximagesrc=disabled \
      -Dqt5=disabled \
      -Dqt6=disabled \
      -Dwaveform=disabled \
      -Ddirectsound=disabled \
      -Dosxaudio=disabled \
      -Dosxvideo=disabled \
      -Ddv1394=disabled \
      -Dtwolame=disabled \
      -Dshout2=disabled \
      -Ddv=disabled \
      -Daalib=disabled \
      -Dadaptivedemux2=disabled
ninja -C build/$QNX_ARCH/gst-plugins-good
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/gst-plugins-good install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- taglib: ID3v2/APEv2 tag writing (id3v2mux, apev2mux); mpg123: MP3 decoding (mpg123audiodec); libcaca: colour text-mode video output (cacasink); speex: the Speex speech codec (speexenc, speexdec); wavpack: WavPack lossless audio (wavpackenc, wavpackdec).
- GStreamer 1.26 requires meson >= 1.4, newer than the build image's default

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gst-plugins-good`.

### 5. What it installs

233 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/gst-plugins-good` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gst-plugins-good
ls dists/8.0/*/ | grep '^gst-plugins-good-'
```

This writes `gst-plugins-good-<ver>-r0.tar.gz` (run time) and `gst-plugins-good-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gst-plugins-good
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gst-plugins-good-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gst-plugins-good-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gst_plugins_good`](../../tests/src/) links gst-plugins-good the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gst-plugins-good`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gst-plugins-good
/usr/local/bin/qnx-port-tests/test_gst_plugins_good
```

```
== gst-plugins-good ==
  ok   ...
PASS gst-plugins-good
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gst_plugins_good` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gst_plugins_good`](../../tests/src/) -- a program linked against gst-plugins-good the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - level (good: audio level meter)
   - audiopanorama (good: audiofx)
   - videoflip (good: videofilter)
   - videocrop (good: videocrop)
   - wavparse (good: wavparse)
   - y4mdec (good: y4m, from bad since 1.28)
   - mp4 muxer (good: isomp4)
   - id3v2mux (good: taglib)
   - apev2mux (good: taglib)
   - mpg123audiodec (good: mpg123)
   - cacasink (good: libcaca)
   - speexenc, speexdec (good: speex)
   - wavpackenc, wavpackdec (good: wavpack)
   - build pipeline through good elements
   - pipeline reaches PLAYING
   - audio flows through audiopanorama and level
   - lamemp3enc ! id3v2mux: the MP3 starts with an ID3v2 tag
   - id3demux reads back the title id3v2mux (taglib) wrote
   - mpg123audiodec decodes the MP3 to raw audio

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | gst-plugins-good 1.24.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/gst-plugins-good-1.24.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.24.10-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.24.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.24.10-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.24.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.24.10-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.24.10-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.26.11-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.26.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r0 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.28.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r1 | ❌ FAIL | 2026-12-20 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.28.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.28.10-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.28.10-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gst-plugins-good-1.28.10-r4.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | gst-plugins-good 1.24.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/gst-plugins-good-1.24.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.24.10-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.24.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.24.10-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.24.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.24.10-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.24.10-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.26.11-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.26.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r0 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.28.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r1 | ❌ FAIL | 2026-12-20 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.28.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.28.10-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.28.10-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gst-plugins-good 1.28.10-r4 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gst-plugins-good-1.28.10-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.28.10**. Kept from earlier: `1.24.10` ([recipe and patches](versions/1.24.10/)), `1.26.11` ([recipe and patches](versions/1.26.11/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gst-plugins-good=<version>`), sources in `ported/gst-plugins-good/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gst-plugins-good`; port one with `scripts/port-update gst-plugins-good`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.28.10
SRCROOT="$SRC_DIR/gstreamer"
SUBDIR=subprojects/gst-plugins-good
# taglib: ID3v2/APEv2 tag writing (id3v2mux, apev2mux); mpg123: MP3 decoding
# (mpg123audiodec); libcaca: colour text-mode video output (cacasink);
# speex: the Speex speech codec (speexenc, speexdec); wavpack: WavPack
# lossless audio (wavpackenc, wavpackdec).
DEPS="gst-plugins-base flac libpng libjpeg-turbo libvpx lame zlib cairo libsoup gdk-pixbuf bzip2 gtk3 taglib mpg123 libcaca speex wavpack"
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dtests=disabled -Dexamples=disabled -Ddoc=disabled -Dnls=enabled
  # ported and enabled
  -Dflac=enabled -Dpng=enabled -Djpeg=enabled -Dvpx=enabled -Dlame=enabled
  -Dy4m=enabled                       # moved here from gst-plugins-bad in 1.28
  -Dcairo=enabled -Dsoup=enabled -Dgdk-pixbuf=enabled -Dbz2=enabled -Dgtk3=enabled
  -Dtaglib=enabled -Dmpg123=enabled -Dlibcaca=enabled -Dspeex=enabled -Dwavpack=enabled
  # Linux-kernel or desktop-only subsystems QNX does not have
  -Dv4l2=disabled -Doss=disabled -Doss4=disabled -Dpulse=disabled
  -Djack=disabled -Dximagesrc=disabled -Dqt5=disabled -Dqt6=disabled
  -Dwaveform=disabled -Ddirectsound=disabled -Dosxaudio=disabled -Dosxvideo=disabled
  -Ddv1394=disabled                   # FireWire (libraw1394/libiec61883)
  # their libraries are not ported (yet): twolame, libshout, libdv, aalib
  -Dtwolame=disabled -Dshout2=disabled
  -Ddv=disabled -Daalib=disabled
  # adaptivedemux2 (DASH/HLS/MSS) is off
  -Dadaptivedemux2=disabled
)

# GStreamer 1.26 requires meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
