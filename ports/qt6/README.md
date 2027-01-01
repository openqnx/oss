# qt6 6.8.1

> Qt 6 cross-platform application and UI framework

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://download.qt.io/archive/qt/6.8/6.8.1/single/qt-everywhere-src-6.8.1.tar.xz |
| SHA-256 | `45e3a9f6d33c92ffe65a1fde1a8eba5b228112df675f7f9026eaa332b2e2edff` |
| Build system | custom (see recipe) |
| QNX patches | 5 |
| Build dependencies | [`zlib`](../zlib/) [`libpng`](../libpng/) [`libjpeg-turbo`](../libjpeg-turbo/) [`freetype`](../freetype/) [`harfbuzz`](../harfbuzz/) [`pcre2`](../pcre2/) [`openssl`](../openssl/) [`icu`](../icu/) [`double-conversion`](../double-conversion/) [`ffmpeg`](../ffmpeg/) [`fontconfig`](../fontconfig/) [`gstreamer`](../gstreamer/) [`gst-plugins-base`](../gst-plugins-base/) [`gst-plugins-bad`](../gst-plugins-bad/) [`libtiff`](../libtiff/) [`libwebp`](../libwebp/) [`zstd`](../zstd/) [`wayland`](../wayland/) [`libxkbcommon`](../libxkbcommon/) [`postgresql`](../postgresql/) [`mariadb-connector-c`](../mariadb-connector-c/) [`krb5`](../krb5/) |
| Run-time dependencies | [`brotli`](../brotli/) [`double-conversion`](../double-conversion/) [`ffmpeg`](../ffmpeg/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`glib`](../glib/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`krb5`](../krb5/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libwebp`](../libwebp/) [`libxkbcommon`](../libxkbcommon/) [`mariadb-connector-c`](../mariadb-connector-c/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`postgresql`](../postgresql/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_qt6_languageserver`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `qt6` (programs, shared libraries, run-time data) and `qt6-dev` (headers, pkg-config/CMake files, static libraries; needs `qt6`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`qt6`](https://openqnx.github.io/oss/package/x86_64/qt6.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qt6.html)) · [`qt6-dev`](https://openqnx.github.io/oss/package/x86_64/qt6-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qt6-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add qt6` (dependencies come along); one version: `apk add qt6=<version>` | `apk del qt6` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install qt6` (dependencies first) | `oss-get remove qt6` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`qt6-dev` the same way, by its own name (`apk add qt6-dev`, `oss-get install qt6-dev`, by hand with its own file and list `qt6-dev.list`); remove it before `qt6`, which it needs.

```sh
# on the QNX target, as root
apk add qt6 qt6-dev
apk add qnx-test-qt6-languageserver && /usr/local/bin/qnx-port-tests/test_qt6_languageserver    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del qt6 qt6-dev qnx-test-qt6-languageserver
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/qt6.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/qt6.list
rm var/lib/manual/qt6.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild qt6` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (94 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild zlib libpng libjpeg-turbo freetype harfbuzz pcre2 openssl icu double-conversion ffmpeg fontconfig gstreamer gst-plugins-base gst-plugins-bad libtiff libwebp zstd wayland libxkbcommon postgresql mariadb-connector-c krb5
```

<details><summary>Full build chain (94)</summary>

[`aom`](../aom/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`double-conversion`](../double-conversion/) [`e2fsprogs`](../e2fsprogs/) [`expat`](../expat/) [`fdk-aac`](../fdk-aac/) [`ffmpeg`](../ffmpeg/) [`file`](../file/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gst-plugins-bad`](../gst-plugins-bad/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`krb5`](../krb5/) [`lame`](../lame/) [`libarchive`](../libarchive/) [`libdrm-headers`](../libdrm-headers/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libnice`](../libnice/) [`libogg`](../libogg/) [`libopenmpt`](../libopenmpt/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libsrtp`](../libsrtp/) [`libtheora`](../libtheora/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`lzo`](../lzo/) [`mariadb-connector-c`](../mariadb-connector-c/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`portaudio`](../portaudio/) [`postgresql`](../postgresql/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`srt`](../srt/) [`svt-av1`](../svt-av1/) [`usrsctp`](../usrsctp/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://download.qt.io/archive/qt/6.8/6.8.1/single/qt-everywhere-src-6.8.1.tar.xz
mkdir -p dist src/qt6
curl -fL -o dist/$(basename $URL) $URL
echo "45e3a9f6d33c92ffe65a1fde1a8eba5b228112df675f7f9026eaa332b2e2edff  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/qt6 --strip-components=1
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/qt6 < ports/qt6/patches/0001-qtmultimedia-alsa-backend-on-qnx-8.patch
patch -p1 -d src/qt6 < ports/qt6/patches/0002-qtgui-wayland-xkbcommon-on-qnx.patch
patch -p1 -d src/qt6 < ports/qt6/patches/0003-qtbase-tls-openssl-4.patch
patch -p1 -d src/qt6 < ports/qt6/patches/0004-qtbase-qprocess-pipe-size.patch
patch -p1 -d src/qt6 < ports/qt6/patches/0005-qtgui-clipboard-on-qnx.patch
```

**[`0001-qtmultimedia-alsa-backend-on-qnx-8.patch`](patches/0001-qtmultimedia-alsa-backend-on-qnx-8.patch)** — qtmultimedia: use the ALSA backend on QNX SDP 8

> Qt's QNX audio backend (src/multimedia/qnx) is written against io-snd's
> <sys/asoundlib.h> and its snd_pcm_plugin_* API, which SDP 8 no longer ships
> ("sys/asoundlib.h: No such file or directory"). SDP 8's libasound offers the
> ALSA API under <alsa/asoundlib.h> instead, which is what Qt's ALSA backend
> uses. Let the alsa feature be enabled on QNX, and build the QNX backend only
> when it is not; qplatformmediadevices.cpp already prefers ALSA to Q_OS_QNX.
>
> ---

Touches: `qtmultimedia/src/multimedia/configure.cmake`, `qtmultimedia/src/multimedia/CMakeLists.txt` · Upstream status: Pending

**[`0002-qtgui-wayland-xkbcommon-on-qnx.patch`](patches/0002-qtgui-wayland-xkbcommon-on-qnx.patch)** — QtGui: look for Wayland and xkbcommon on QNX too

> QtGui looks for Wayland only on Linux and for xkbcommon only where X11 is
> supported, so on QNX its wayland and xkbcommon features cannot be enabled
> ("Feature "wayland": Forcing to "ON" breaks its condition: TARGET
> Wayland::Client") although both libraries are there (ports/wayland,
> ports/libxkbcommon). QNX has Wayland compositors (labwc, the QNX
> desktop), and Qt Wayland's client plugin -- the way Qt programs run on
> them -- requires QtGui's wayland feature ("Qt Gui has been built without
> 'wayland' feature") and maps keys with xkbcommon. Look for both on QNX too.

Touches: `qtbase/src/gui/configure.cmake` · Upstream status: QNX-specific

**[`0003-qtbase-tls-openssl-4.patch`](patches/0003-qtbase-tls-openssl-4.patch)** — qtbase: build the OpenSSL TLS backend against OpenSSL 4

> OpenSSL 4.0 made ASN1_STRING opaque and changed several X509 getters to
> return const pointers (X509_get_subject_name, X509_get_issuer_name,
> X509_get_ext, X509_NAME_get_entry, X509_NAME_ENTRY_get_data/_object,
> X509_EXTENSION_get_data/_object). With -openssl-linked, Qt's q_* wrappers
> return those results as non-const pointers, which C++ rejects ("invalid
> conversion from 'const X509_NAME*' to 'X509_NAME*'"); cast them back in the
> eight wrappers (Qt only reads through them). qx509_openssl.cpp read the
> data/length fields of ASN1_STRING (key id, IP address SAN, serial number)
> directly; use ASN1_STRING_get0_data()/ASN1_STRING_length(), available since
> OpenSSL 1.1.0, instead. Behaviour is unchanged on OpenSSL 3.
>
> ---

Touches: `qtbase/src/plugins/tls/openssl/qsslsocket_openssl_symbols.cpp`, `qtbase/src/plugins/tls/openssl/qx509_openssl.cpp` · Upstream status: Pending

**[`0004-qtbase-qprocess-pipe-size.patch`](patches/0004-qtbase-qprocess-pipe-size.patch)** — Why: QProcess lost most of what a short-lived program wrote. It asks a pipe

> with ioctl(FIONREAD) how much there is to read; QNX's pipe manager can answer
> ENOTTY, and QProcess then read one byte at a time. When the program ended
> before the rest was read, waitForFinished() returned with the output cut
> ("fro" of "from-child"). Without an answer read as much as a pipe can hold
> (65011 bytes were measured): the descriptor does not block, and the unused
> part of the buffer is given back.

Touches: `qtbase/src/corelib/io/qprocess_unix.cpp`

**[`0005-qtgui-clipboard-on-qnx.patch`](patches/0005-qtgui-clipboard-on-qnx.patch)** — QtGui: enable the clipboard feature on QNX

> Qt's configuration turns its "clipboard" feature off for every QNX build
> (src/gui/configure.cmake: CONDITION NOT INTEGRITY AND NOT QNX AND NOT
> rtems). The feature is public and not only about the qnx platform plugin:
> without it QtGui has no QClipboard and no QGuiApplication::clipboard(),
> QLineEdit, QTextEdit and QPlainTextEdit lose cut(), copy() and paste(), Qt
> Quick's TextInput and TextEdit lose theirs, and Qt Wayland's client is built
> without its data-device clipboard -- so Qt programs cannot copy and paste on
> a Wayland compositor either, and programs that use QClipboard need a patch
> to compile at all ("incomplete type 'QClipboard'").
>
> The reason for the condition is the qnx platform plugin: its clipboard
> (qqnxclipboard.cpp) is written for BlackBerry 10's libclipboard
> (<clipboard/clipboard.h>) and is only built with PPS; SDP 8 has neither.
> With the feature on and PPS off, QQnxIntegration::clipboard() returned the
> null pointer it was initialised with, which QClipboard dereferences.
>
> Drop QNX from the condition, and without PPS let the qnx plugin return
> QPlatformIntegration's default clipboard, as the offscreen, minimal and vnc
> plugins do: it keeps the data within the process, so copy and paste works
> inside one program on Screen. Between programs it works where the platform
> plugin has a clipboard of its own (Qt Wayland). With PPS the plugin is
> built as before.

Touches: `qtbase/src/gui/configure.cmake`, `qtbase/src/plugins/platforms/qnx/qqnxintegration.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/qt6; B=build/$QNX_ARCH/qt6; mkdir -p $B
```

```bash
do_configure() {
  if [ ! -x "$QT_HOST/bin/qmake" ]; then
    local hb="$BUILD_DIR/host/qt6-$VERSION"; mkdir -p "$hb"
    ( cd "$hb" && env -u CC -u CXX -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR "$S/configure" \
        -prefix "$QT_HOST" -submodules "$QT_SUBMODULES" -release -nomake examples -nomake tests \
        -no-opengl -no-feature-vulkan -- -G Ninja && cmake --build . --parallel && cmake --install . ) || return 1
  fi
  # Qt derives QNX itself, from qt_set01(QNX CMAKE_SYSTEM_NAME STREQUAL "QNX"),
  # whose unquoted ${ARGN} reads the literal QNX as a variable: with the
  # shared toolchain's set(QNX TRUE) in force it compares against "TRUE" and
  # turns QNX off, so neither the qnx platform plugin nor qtmultimedia's QNX
  # audio backend is built ("qqnxmediadevices_p.h: No such file or
  # directory"). Wrap the toolchain and drop QNX for Qt to set.
  printf 'include("%s")\nunset(QNX)\n' "$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" > "$B/qt-toolchain.cmake"
  ( cd "$B" && "$S/configure" -prefix "$PREFIX" -qt-host-path "$QT_HOST" \
      -submodules "$QT_SUBMODULES" -release -nomake examples -nomake tests \
      -opengl es2 -qpa qnx -system-zlib -system-libpng -system-libjpeg -system-freetype -system-harfbuzz \
      -system-pcre -openssl-linked -icu -no-feature-qdoc -no-feature-clang -no-feature-backtrace -no-eglfs -no-kms -feature-alsa -no-feature-mmrenderer -no-sbom -feature-clipboard \
      -feature-wayland -xkbcommon -no-xcb -no-feature-gtk3 -no-feature-accessibility-atspi-bridge -no-libinput -no-mtdev -no-tslib -no-evdev \
      -no-feature-system-libb2 -no-feature-system-textmarkdownreader -no-feature-cups \
      -- -G Ninja -DCMAKE_TOOLCHAIN_FILE="$B/qt-toolchain.cmake" -DQT_QMAKE_TARGET_MKSPEC="$(_qt_mkspec)" \
      -DQT_HOST_PATH_CMAKE_DIR="$QT_HOST/lib/cmake" )
}
```

```bash
do_build() { cmake --build "$B" --parallel; }
```

```bash
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Qt 6.8.1, the release qnx-ports builds. Qt supports QNX as a target itself (QPA plugin "qnx" on Screen + EGL/GLES2 from the SDP); the source patches move Qt Multimedia's audio onto SDP 8's ALSA API and let QtGui find Wayland and xkbcommon on QNX (patches/). Modules: the commonly used set rather than all 40 (QtWebEngine, for one, does not support QNX). configure adds what these need: Qt Quick 3D, Quick Timeline (qtmultimedia's spatial audio) and Qt Language Server (qttools' qmlls) are in this package too. The other add-on modules are ports of their own, built against this one: ports/qt6-<module> (scripts/lib/qt6-module.sh). A Qt cross build needs a host Qt of the same version for its tools (moc, rcc, uic, qsb, ...); it is built from the same source into hosttools/qt6-$VERSION, once for both architectures.
- Qt's QNX mkspecs: qnx-aarch64le-qcc and qnx-x86-64-qcc (dashes, not the x86_64 of the architecture name: "Unknown platform qnx-x86_64-qcc").
- EGLFS and KMS are off: they are Linux's DRM/KMS display integration; on QNX Qt draws through its qnx platform plugin (Screen). backtrace is off: QNX has no glibc backtrace() ("'::backtrace' has not been declared" in qlogging.cpp). wayland and libxkbcommon: QtGui's wayland feature (the QWaylandApplication native interface), without which Qt Wayland's client (ports/qt6-wayland, Qt programs on labwc) does not build ("Qt Gui has been built without 'wayland' feature"), and xkbcommon, which the wayland client maps keyboard input with. Wayland itself is only headers here: QtGui does not link it. What else configure would now find in staging stays off, as it was before (Qt's xcb plugin, the GTK 3 theme, the AT-SPI bridge, the Linux input drivers, CUPS printing; Qt's own copies of libb2 and md4c -- staging's md4c is newer than Qt 6.8 expects: "static assertion failed" in qtextmarkdownimporter.cpp): -no-xcb -no-feature-gtk3 -no-feature-accessibility-atspi-bridge -no-libinput -no-mtdev -no-tslib -no-evdev -no-feature-system-libb2 -no-feature-system-textmarkdownreader -no-feature-cups. QT_HOST_PATH_CMAKE_DIR spelled like -qt-host-path: a rebuild over the staged Qt otherwise takes the host CMake directory that staged Qt recorded, from a workspace reached through another path, and CMake's re-rooting then misses the host tools ("Failed to find the host tool Qt6::qsb"; docs/porting-hazards.md). qdoc (and the libclang it needs) is off for the target as it is for the host build: the target configure otherwise looks for the host's qdoc ("Failed to find the host tool Qt6::qdoc"). -no-feature-mmrenderer: SDP 8.0.6 ships mm-renderer, and Qt then builds its QNX media plugin, which includes the io-audio classes of QtMultimedia that -feature-alsa replaces ("private/qqnxaudiodevice_p.h: No such file"). SDP 8.0 had no mm-renderer, so the plugin was never built there either. postgresql, mariadb-connector-c and krb5 are dependencies because configure takes them when they are staged: the QPSQL and QMYSQL drivers of Qt SQL (plugins/sqldrivers, libpq and libmariadb) and QtNetwork's GSSAPI authentication (libgssapi_krb5). Declared, the build no longer depends on whether they happened to be built first. -feature-clipboard: Qt turns QClipboard off for QNX because its qnx plugin has a clipboard only for BlackBerry 10's libclipboard. The patch lifts that (the qnx plugin then keeps the clipboard within the process; Qt Wayland's client has a real one); the option makes configure stop if the feature could not be enabled, instead of quietly building without it.
- STAGE is the component's pkgroot while installing, so install there. SBOM generation is off (-no-sbom): at install time it checksums files at the configured prefix, ignoring --prefix ("Cannot find 'lib/libQt6Core.so.6.8.1' to compute its checksum"), and with DESTDIR it then could not find the other modules' SBOM documents ("Could not find external SBOM document").

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH qt6`.

### 5. What it installs

10904 files under `/usr/local`: 264 shared-library entries, 16 programs, 5196 headers.

```
/usr/local/lib/libQt6Charts.so
/usr/local/lib/libQt6Charts.so.6
/usr/local/lib/libQt6Charts.so.6.8.1
/usr/local/lib/libQt6ChartsQml.so
/usr/local/lib/libQt6ChartsQml.so.6
/usr/local/lib/libQt6ChartsQml.so.6.8.1
/usr/local/lib/libQt6Concurrent.so
/usr/local/lib/libQt6Concurrent.so.6
/usr/local/lib/libQt6Concurrent.so.6.8.1
/usr/local/lib/libQt6Core.so
/usr/local/lib/libQt6Core.so.6
/usr/local/lib/libQt6Core.so.6.8.1
/usr/local/lib/libQt6Core5Compat.so
/usr/local/lib/libQt6Core5Compat.so.6
/usr/local/lib/libQt6Core5Compat.so.6.8.1
/usr/local/lib/libQt6DBus.so
...
```

The complete list is `stage/<arch>/.manifest/qt6` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa qt6
ls dists/8.0/*/ | grep '^qt6-'
```

This writes `qt6-<ver>-r0.tar.gz` (run time) and `qt6-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add qt6
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/qt6-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/qt6-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_qt6_languageserver`](../../tests/src/) links qt6 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-qt6-languageserver`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-qt6-languageserver
/usr/local/bin/qnx-port-tests/test_qt6_languageserver
```

```
== qt6 ==
  ok   ...
PASS qt6
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_qt6_languageserver` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_qt6_languageserver`](../../tests/src/) -- a program linked against qt6 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - one framed reply, Content-Length matches the body
   - request add(40, 2) -> result 42, id 1
   - unknown method -> error -32601 (two messages in one read)
   - notification delivered to its handler (no reply)
   - malformed JSON -> error -32700

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | qt6 6.8.1-r2 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/qt6-6.8.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/qt6-6.8.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/qt6-6.8.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/qt6-6.8.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/qt6-6.8.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r4 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/qt6-6.8.1-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r5 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/qt6-6.8.1-r5.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r6 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/qt6-6.8.1-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | qt6 6.8.1-r2 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/qt6-6.8.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/qt6-6.8.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/qt6-6.8.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r2 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/qt6-6.8.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/qt6-6.8.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r4 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/qt6-6.8.1-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r5 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/qt6-6.8.1-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qt6 6.8.1-r6 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/qt6-6.8.1-r6.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.8.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add qt6=<version>`), sources in `ported/qt6/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates qt6`; port one with `scripts/port-update qt6`.

<details><summary>recipe.sh</summary>

```bash
VERSION=6.8.1
TARBALL=https://download.qt.io/archive/qt/6.8/6.8.1/single/qt-everywhere-src-6.8.1.tar.xz
SHA256=45e3a9f6d33c92ffe65a1fde1a8eba5b228112df675f7f9026eaa332b2e2edff
DEPS="zlib libpng libjpeg-turbo freetype harfbuzz pcre2 openssl icu double-conversion ffmpeg fontconfig gstreamer gst-plugins-base gst-plugins-bad libtiff libwebp zstd wayland libxkbcommon postgresql mariadb-connector-c krb5"
BUILDSYS=custom
# Qt 6.8.1, the release qnx-ports builds. Qt supports QNX as a target itself
# (QPA plugin "qnx" on Screen + EGL/GLES2 from the SDP); the source patches
# move Qt Multimedia's audio onto SDP 8's ALSA API and let QtGui find Wayland
# and xkbcommon on QNX (patches/).
# Modules: the commonly used set rather than all 40 (QtWebEngine, for one, does
# not support QNX). configure adds what these need: Qt Quick 3D, Quick
# Timeline (qtmultimedia's spatial audio) and Qt Language Server (qttools'
# qmlls) are in this package too. The other add-on modules are ports of their
# own, built against this one: ports/qt6-<module> (scripts/lib/qt6-module.sh).
#
# A Qt cross build needs a host Qt of the same version for its tools (moc, rcc,
# uic, qsb, ...); it is built from the same source into hosttools/qt6-$VERSION,
# once for both architectures.
QT_SUBMODULES="qtbase,qtshadertools,qtdeclarative,qtsvg,qtimageformats,qt5compat,qtserialport,qtserialbus,qtwebsockets,qtcharts,qtvirtualkeyboard,qttools,qtmultimedia"
QT_HOST="$WS/hosttools/qt6-$VERSION"
# Qt's QNX mkspecs: qnx-aarch64le-qcc and qnx-x86-64-qcc (dashes, not the
# x86_64 of the architecture name: "Unknown platform qnx-x86_64-qcc").
_qt_mkspec() { case "$QNX_ARCH" in aarch64le) echo qnx-aarch64le-qcc ;; x86_64) echo qnx-x86-64-qcc ;; esac; }
# EGLFS and KMS are off: they are Linux's DRM/KMS display integration; on QNX Qt
# draws through its qnx platform plugin (Screen).
# backtrace is off: QNX has no glibc backtrace() ("'::backtrace' has not been
# declared" in qlogging.cpp).
# wayland and libxkbcommon: QtGui's wayland feature (the QWaylandApplication
# native interface), without which Qt Wayland's client (ports/qt6-wayland,
# Qt programs on labwc) does not build ("Qt Gui has been built without
# 'wayland' feature"), and xkbcommon, which the wayland client maps keyboard
# input with. Wayland itself is only headers here: QtGui does not link it.
# What else configure would now find in staging stays off, as it was before
# (Qt's xcb plugin, the GTK 3 theme, the AT-SPI bridge, the Linux input
# drivers, CUPS printing; Qt's own copies of libb2 and md4c -- staging's md4c
# is newer than Qt 6.8 expects: "static assertion failed" in
# qtextmarkdownimporter.cpp): -no-xcb -no-feature-gtk3
# -no-feature-accessibility-atspi-bridge -no-libinput -no-mtdev -no-tslib
# -no-evdev -no-feature-system-libb2 -no-feature-system-textmarkdownreader
# -no-feature-cups.
# QT_HOST_PATH_CMAKE_DIR spelled like -qt-host-path: a rebuild over the
# staged Qt otherwise takes the host CMake directory that staged Qt recorded,
# from a workspace reached through another path, and CMake's re-rooting then
# misses the host tools ("Failed to find the host tool Qt6::qsb";
# docs/porting-hazards.md).
# qdoc (and the libclang it needs) is off for the target as it is for the
# host build: the target configure otherwise looks for the host's qdoc
# ("Failed to find the host tool Qt6::qdoc").
# -no-feature-mmrenderer: SDP 8.0.6 ships mm-renderer, and Qt then builds its
# QNX media plugin, which includes the io-audio classes of QtMultimedia that
# -feature-alsa replaces ("private/qqnxaudiodevice_p.h: No such file").
# SDP 8.0 had no mm-renderer, so the plugin was never built there either.
# postgresql, mariadb-connector-c and krb5 are dependencies because configure
# takes them when they are staged: the QPSQL and QMYSQL drivers of Qt SQL
# (plugins/sqldrivers, libpq and libmariadb) and QtNetwork's GSSAPI
# authentication (libgssapi_krb5). Declared, the build no longer depends on
# whether they happened to be built first.
# -feature-clipboard: Qt turns QClipboard off for QNX because its qnx plugin
# has a clipboard only for BlackBerry 10's libclipboard. The patch lifts that
# (the qnx plugin then keeps the clipboard within the process; Qt Wayland's
# client has a real one); the option makes configure stop if the feature
# could not be enabled, instead of quietly building without it.
do_configure() {
  if [ ! -x "$QT_HOST/bin/qmake" ]; then
    local hb="$BUILD_DIR/host/qt6-$VERSION"; mkdir -p "$hb"
    ( cd "$hb" && env -u CC -u CXX -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR "$S/configure" \
        -prefix "$QT_HOST" -submodules "$QT_SUBMODULES" -release -nomake examples -nomake tests \
        -no-opengl -no-feature-vulkan -- -G Ninja && cmake --build . --parallel && cmake --install . ) || return 1
  fi
  # Qt derives QNX itself, from qt_set01(QNX CMAKE_SYSTEM_NAME STREQUAL "QNX"),
  # whose unquoted ${ARGN} reads the literal QNX as a variable: with the
  # shared toolchain's set(QNX TRUE) in force it compares against "TRUE" and
  # turns QNX off, so neither the qnx platform plugin nor qtmultimedia's QNX
  # audio backend is built ("qqnxmediadevices_p.h: No such file or
  # directory"). Wrap the toolchain and drop QNX for Qt to set.
  printf 'include("%s")\nunset(QNX)\n' "$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" > "$B/qt-toolchain.cmake"
  ( cd "$B" && "$S/configure" -prefix "$PREFIX" -qt-host-path "$QT_HOST" \
      -submodules "$QT_SUBMODULES" -release -nomake examples -nomake tests \
      -opengl es2 -qpa qnx -system-zlib -system-libpng -system-libjpeg -system-freetype -system-harfbuzz \
      -system-pcre -openssl-linked -icu -no-feature-qdoc -no-feature-clang -no-feature-backtrace -no-eglfs -no-kms -feature-alsa -no-feature-mmrenderer -no-sbom -feature-clipboard \
      -feature-wayland -xkbcommon -no-xcb -no-feature-gtk3 -no-feature-accessibility-atspi-bridge -no-libinput -no-mtdev -no-tslib -no-evdev \
      -no-feature-system-libb2 -no-feature-system-textmarkdownreader -no-feature-cups \
      -- -G Ninja -DCMAKE_TOOLCHAIN_FILE="$B/qt-toolchain.cmake" -DQT_QMAKE_TARGET_MKSPEC="$(_qt_mkspec)" \
      -DQT_HOST_PATH_CMAKE_DIR="$QT_HOST/lib/cmake" )
}
do_build() { cmake --build "$B" --parallel; }
# STAGE is the component's pkgroot while installing, so install there.
# SBOM generation is off (-no-sbom): at install time it checksums files at the
# configured prefix, ignoring --prefix ("Cannot find 'lib/libQt6Core.so.6.8.1'
# to compute its checksum"), and with DESTDIR it then could not find the
# other modules' SBOM documents ("Could not find external SBOM document").
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
