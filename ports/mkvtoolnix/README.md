# mkvtoolnix 104.0

> MKVToolNix: mkvmerge, mkvinfo, mkvextract and mkvpropedit -- create, inspect, split and edit Matroska files

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://mkvtoolnix.download/sources/mkvtoolnix-104.0.tar.xz |
| SHA-256 | `8f07b39d6cea1aad029f253e0e6e6a54c0e0f3ba91bfc3b2157915630d48a62b` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`libebml`](../libebml/) [`libmatroska`](../libmatroska/) [`qt6`](../qt6/) [`boost`](../boost/) [`gmp`](../gmp/) [`fmt`](../fmt/) [`pugixml`](../pugixml/) [`nlohmann_json`](../nlohmann_json/) [`taglib`](../taglib/) [`zlib`](../zlib/) [`libogg`](../libogg/) [`libvorbis`](../libvorbis/) [`flac`](../flac/) [`libdvdread`](../libdvdread/) [`gettext`](../gettext/) |
| Run-time dependencies | [`boost`](../boost/) [`flac`](../flac/) [`fmt`](../fmt/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`libdvdread`](../libdvdread/) [`libebml`](../libebml/) [`libiconv`](../libiconv/) [`libmatroska`](../libmatroska/) [`libogg`](../libogg/) [`libvorbis`](../libvorbis/) [`pugixml`](../pugixml/) [`qt6`](../qt6/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mkvtoolnix`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mkvtoolnix` (programs, shared libraries, run-time data) and `mkvtoolnix-dev` (headers, pkg-config/CMake files, static libraries; needs `mkvtoolnix`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mkvtoolnix`](https://openqnx.github.io/oss/package/x86_64/mkvtoolnix.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mkvtoolnix.html)) · [`mkvtoolnix-dev`](https://openqnx.github.io/oss/package/x86_64/mkvtoolnix-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mkvtoolnix-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mkvtoolnix` (dependencies come along); one version: `apk add mkvtoolnix=<version>` | `apk del mkvtoolnix` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mkvtoolnix` (dependencies first) | `oss-get remove mkvtoolnix` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mkvtoolnix-dev` the same way, by its own name (`apk add mkvtoolnix-dev`, `oss-get install mkvtoolnix-dev`, by hand with its own file and list `mkvtoolnix-dev.list`); remove it before `mkvtoolnix`, which it needs.

```sh
# on the QNX target, as root
apk add mkvtoolnix mkvtoolnix-dev
apk add qnx-test-mkvtoolnix && /usr/local/bin/qnx-port-tests/test_mkvtoolnix    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mkvtoolnix mkvtoolnix-dev qnx-test-mkvtoolnix
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mkvtoolnix.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mkvtoolnix.list
rm var/lib/manual/mkvtoolnix.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mkvtoolnix` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (103 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libebml libmatroska qt6 boost gmp fmt pugixml nlohmann_json taglib zlib libogg libvorbis flac libdvdread gettext
```

<details><summary>Full build chain (103)</summary>

[`aom`](../aom/) [`boost`](../boost/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`double-conversion`](../double-conversion/) [`e2fsprogs`](../e2fsprogs/) [`expat`](../expat/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fmt`](../fmt/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gmp`](../gmp/) [`graphite2`](../graphite2/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`krb5`](../krb5/) [`lame`](../lame/) [`libarchive`](../libarchive/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libebml`](../libebml/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libmatroska`](../libmatroska/) [`libnice`](../libnice/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libsrtp`](../libsrtp/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`mariadb-connector-c`](../mariadb-connector-c/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`nlohmann_json`](../nlohmann_json/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`portaudio`](../portaudio/) [`postgresql`](../postgresql/) [`pthread-stubs`](../pthread-stubs/) [`pugixml`](../pugixml/) [`python3`](../python3/) [`qt6`](../qt6/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`svt-av1`](../svt-av1/) [`taglib`](../taglib/) [`usrsctp`](../usrsctp/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://mkvtoolnix.download/sources/mkvtoolnix-104.0.tar.xz
mkdir -p dist src/mkvtoolnix
curl -fL -o dist/$(basename $URL) $URL
echo "8f07b39d6cea1aad029f253e0e6e6a54c0e0f3ba91bfc3b2157915630d48a62b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/mkvtoolnix --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mkvtoolnix < ports/mkvtoolnix/patches/0001-qnx-no-explicit-libstdcxx.patch
```

**[`0001-qnx-no-explicit-libstdcxx.patch`](patches/0001-qnx-no-explicit-libstdcxx.patch)** — Do not link libstdc++ next to libc++ on QNX.

> The Rakefile adds "-lstdc++" to every program. The C++ runtime of the QNX
> compiler is libc++ (the driver links it itself, and every C++ library the
> programs use is built against it), so the explicit flag made each program
> load a second, unused C++ runtime (NEEDED libstdc++.so.6 and libc++.so.2).
> The compiler driver's own choice is enough.

Touches: `Rakefile` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mkvtoolnix; B=build/$QNX_ARCH/mkvtoolnix; mkdir -p $B
```

```bash
do_configure() {
  local spec; case "$QNX_ARCH" in aarch64le) spec=qnx-aarch64le-qcc ;; x86_64) spec=qnx-x86-64-qcc ;; esac
  cat > "$B/qt.conf" <<Q
[Paths]
Prefix=$STAGE$PREFIX
HostPrefix=$WS/hosttools/qt6-$QT_VER
HostBinaries=bin
HostLibraries=lib
HostLibraryExecutables=libexec
HostData=$STAGE$PREFIX
TargetSpec=$spec
HostSpec=linux-g++
Q
  printf '#!/bin/sh\nexec "%s" -qtconf "%s" "$@"\n' "$WS/hosttools/qt6-$QT_VER/bin/qmake6" "$B/qt.conf" > "$B/qmake6-target" && \
  chmod +x "$B/qmake6-target" || return 1
  rm -rf "$B/tree" && cp -a "$S" "$B/tree" || return 1
  cd "$B/tree" && \
  CC="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" CXX="$QNX_HOST/usr/bin/$QNX_TRIPLE-g++" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
  CFLAGS="-D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-}" CXXFLAGS="-D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-}" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lsocket" \
  ./configure --host="$QNX_TRIPLE" --build=x86_64-linux-gnu --prefix="$PREFIX" \
    --disable-gui --disable-update-check --disable-precompiled-headers \
    --with-qmake6="$B/qmake6-target" \
    --with-boost="$STAGE$PREFIX" --with-boost-libdir="$STAGE$PREFIX/lib" \
    --with-extra-includes="$STAGE$PREFIX/include/utf8cpp" \
    --with-dvdread --with-gettext
}
```

```bash
do_build() {
  cd "$B/tree" && sed -i -e 's/^GTEST_TYPE = .*/GTEST_TYPE =/' \
                         -e 's| -Wl,-rpath,[^ ]*||g; s|= -Wl,-rpath,[^ ]* |= |' build-config && \
  rake V=1 -j"$(nproc)"
}
```

```bash
do_install() { cd "$B/tree" && rake V=1 DESTDIR="$STAGE" install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- MKVToolNix: the Matroska tools -- mkvmerge (multiplex video, audio and subtitle streams from most containers into MKV/WebM, split, append), mkvinfo (show a file's structure), mkvextract (tracks, attachments, chapters, tags, cue sheets, timestamps) and mkvpropedit (change properties, chapters, tags and attachments in place). The command-line tools only: the Qt GUI (mkvtoolnix-gui) is not built.
- libebml, libmatroska: the container; qt6: QtCore is required by the command-line tools too (MIME types, regular expressions, date/time); boost (headers, filesystem) with gmp (Boost.Multiprecision's backend for exact timestamp arithmetic); fmt, pugixml, nlohmann_json, utfcpp (taglib): the ported ones instead of the copies in lib/; libogg, libvorbis, flac: Ogg/Vorbis/FLAC readers; zlib: compressed tracks; libdvdread: chapters from DVDs; gettext: the translated messages (libintl).
- configure + rake (Ruby), which build inside the source tree: done in a copy of it ($B/tree), one per architecture. - The compiler is the cross GCC driver rather than qcc/q++: configure reads the compiler type and version from "$CXX --version", which q++ answers in its own format (hazard: the driver, not GCC). - Qt is found by running qmake6 on a dummy project and reading the flags out of the Makefile it writes: the host Qt's qmake (hosttools/qt6-<version>) with a qt.conf that names the ported Qt 6 for the target, as ports/qdirstat does, wrapped in a script that --with-qmake6 takes. - --disable-gui: only QtCore is asked for. --disable-update-check goes with it (the online check is a GUI feature). No precompiled headers (a build-time optimisation that the cross driver gains nothing from). - utfcpp (headers) comes with the taglib component, as <utf8cpp/utf8.h>; MKVToolNix includes <utf8.h>. - Man pages are built from the DocBook sources with xsltproc (English; the translated ones need po4a, which is not a build tool here).
- With googletest staged the default target also builds MKVToolNix's own unit test programs, and that list names a GUI test the --disable-gui build has no rule for ("Don't know how to build task 'tests/unit/gui/gui'"). They are not installed and cannot run in a cross build: GTEST_TYPE is cleared so that the default target is the programs. qmake's link flags (QT_LIBS) carry -Wl,-rpath,<stage>/lib, which would put the build directory into every program as DT_RPATH: removed (-rpath-link stays).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mkvtoolnix`.

### 5. What it installs

36 files under `/usr/local`, 4 programs.

```
/usr/local/bin/mkvextract
/usr/local/bin/mkvinfo
/usr/local/bin/mkvmerge
/usr/local/bin/mkvpropedit
```

The complete list is `stage/<arch>/.manifest/mkvtoolnix` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mkvtoolnix
ls dists/8.0/*/ | grep '^mkvtoolnix-'
```

This writes `mkvtoolnix-<ver>-r0.tar.gz` (run time) and `mkvtoolnix-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mkvtoolnix
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mkvtoolnix-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mkvtoolnix-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mkvtoolnix`](../../tests/src/) links mkvtoolnix the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mkvtoolnix`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mkvtoolnix
/usr/local/bin/qnx-port-tests/test_mkvtoolnix
```

```
== mkvtoolnix ==
  ok   ...
PASS mkvtoolnix
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mkvtoolnix` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mkvtoolnix`](../../tests/src/) -- a program linked against mkvtoolnix the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … --version: …
   - WAV file written: 44-byte header and 16000 data bytes
   - mkvmerge wrote out.mkv (… bytes)
   - out.mkv starts with the EBML magic 1A 45 DF A3
   - mkvmerge -J identifies the file
   - container: Matroska, recognized
   - segment title \
   - 2 tracks
   - audio track: A_PCM/INT/LIT
   - audio: 1 channel
   - audio: 8000 Hz
   - audio: 16 bits
   - subtitle track: S_TEXT/UTF8
   - languages eng (audio) and ger (subtitles)
   - mkvinfo: Title: QNX test
   - mkvinfo: both codec IDs
   - mkvinfo: audio track, 16 bits
   - mkvinfo: document type matroska
   - mkvinfo: duration … (one second of audio)
   - mkvextract wrote both tracks
   - extracted audio: the same 16000 bytes
   - extracted subtitles: both lines and the timestamps
   - mkvpropedit changed the title in place
   - remux with --no-subtitles: 1 track left
   - a text file is refused (exit status 2)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mkvtoolnix 104.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mkvtoolnix-104.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mkvtoolnix 104.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/mkvtoolnix-104.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mkvtoolnix 104.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mkvtoolnix-104.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mkvtoolnix 104.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/mkvtoolnix-104.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **104.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mkvtoolnix=<version>`), sources in `ported/mkvtoolnix/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mkvtoolnix`; port one with `scripts/port-update mkvtoolnix`.

<details><summary>recipe.sh</summary>

```bash
# MKVToolNix: the Matroska tools -- mkvmerge (multiplex video, audio and
# subtitle streams from most containers into MKV/WebM, split, append),
# mkvinfo (show a file's structure), mkvextract (tracks, attachments,
# chapters, tags, cue sheets, timestamps) and mkvpropedit (change
# properties, chapters, tags and attachments in place).
# The command-line tools only: the Qt GUI (mkvtoolnix-gui) is not built.
VERSION=104.0
TARBALL=https://mkvtoolnix.download/sources/mkvtoolnix-104.0.tar.xz
SHA256=8f07b39d6cea1aad029f253e0e6e6a54c0e0f3ba91bfc3b2157915630d48a62b
# libebml, libmatroska: the container; qt6: QtCore is required by the
# command-line tools too (MIME types, regular expressions, date/time);
# boost (headers, filesystem) with gmp (Boost.Multiprecision's backend for
# exact timestamp arithmetic); fmt, pugixml, nlohmann_json, utfcpp (taglib): the
# ported ones instead of the copies in lib/; libogg, libvorbis, flac:
# Ogg/Vorbis/FLAC readers; zlib: compressed tracks; libdvdread: chapters
# from DVDs; gettext: the translated messages (libintl).
DEPS="libebml libmatroska qt6 boost gmp fmt pugixml nlohmann_json taglib zlib libogg libvorbis flac libdvdread gettext"
BUILDSYS=custom
# configure + rake (Ruby), which build inside the source tree: done in a
# copy of it ($B/tree), one per architecture.
# - The compiler is the cross GCC driver rather than qcc/q++: configure
#   reads the compiler type and version from "$CXX --version", which q++
#   answers in its own format (hazard: the driver, not GCC).
# - Qt is found by running qmake6 on a dummy project and reading the
#   flags out of the Makefile it writes: the host Qt's qmake
#   (hosttools/qt6-<version>) with a qt.conf that names the ported Qt 6 for
#   the target, as ports/qdirstat does, wrapped in a script that
#   --with-qmake6 takes.
# - --disable-gui: only QtCore is asked for. --disable-update-check goes
#   with it (the online check is a GUI feature). No precompiled headers
#   (a build-time optimisation that the cross driver gains nothing from).
# - utfcpp (headers) comes with the taglib component, as
#   <utf8cpp/utf8.h>; MKVToolNix includes <utf8.h>.
# - Man pages are built from the DocBook sources with xsltproc (English;
#   the translated ones need po4a, which is not a build tool here).
QT_VER=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/qt6/recipe.sh")
do_configure() {
  local spec; case "$QNX_ARCH" in aarch64le) spec=qnx-aarch64le-qcc ;; x86_64) spec=qnx-x86-64-qcc ;; esac
  cat > "$B/qt.conf" <<Q
[Paths]
Prefix=$STAGE$PREFIX
HostPrefix=$WS/hosttools/qt6-$QT_VER
HostBinaries=bin
HostLibraries=lib
HostLibraryExecutables=libexec
HostData=$STAGE$PREFIX
TargetSpec=$spec
HostSpec=linux-g++
Q
  printf '#!/bin/sh\nexec "%s" -qtconf "%s" "$@"\n' "$WS/hosttools/qt6-$QT_VER/bin/qmake6" "$B/qt.conf" > "$B/qmake6-target" && \
  chmod +x "$B/qmake6-target" || return 1
  rm -rf "$B/tree" && cp -a "$S" "$B/tree" || return 1
  cd "$B/tree" && \
  CC="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" CXX="$QNX_HOST/usr/bin/$QNX_TRIPLE-g++" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
  CFLAGS="-D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-}" CXXFLAGS="-D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-}" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lsocket" \
  ./configure --host="$QNX_TRIPLE" --build=x86_64-linux-gnu --prefix="$PREFIX" \
    --disable-gui --disable-update-check --disable-precompiled-headers \
    --with-qmake6="$B/qmake6-target" \
    --with-boost="$STAGE$PREFIX" --with-boost-libdir="$STAGE$PREFIX/lib" \
    --with-extra-includes="$STAGE$PREFIX/include/utf8cpp" \
    --with-dvdread --with-gettext
}
# With googletest staged the default target also builds MKVToolNix's own
# unit test programs, and that list names a GUI test the --disable-gui
# build has no rule for ("Don't know how to build task
# 'tests/unit/gui/gui'"). They are not installed and cannot run in a cross
# build: GTEST_TYPE is cleared so that the default target is the programs.
# qmake's link flags (QT_LIBS) carry -Wl,-rpath,<stage>/lib, which would
# put the build directory into every program as DT_RPATH: removed
# (-rpath-link stays).
do_build() {
  cd "$B/tree" && sed -i -e 's/^GTEST_TYPE = .*/GTEST_TYPE =/' \
                         -e 's| -Wl,-rpath,[^ ]*||g; s|= -Wl,-rpath,[^ ]* |= |' build-config && \
  rake V=1 -j"$(nproc)"
}
do_install() { cd "$B/tree" && rake V=1 DESTDIR="$STAGE" install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
