# tumbler 4.20.2

> D-Bus thumbnailing service for Xfce applications

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.xfce.org/src/xfce/tumbler/4.20/tumbler-4.20.2.tar.bz2 |
| SHA-256 | `aa77fd90a88b83467cd8d2b39d80e4518ba2903d2e4ca50d32d1b96996685015` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`dbus`](../dbus/) [`gdk-pixbuf`](../gdk-pixbuf/) [`libgsf`](../libgsf/) [`ffmpegthumbnailer`](../ffmpegthumbnailer/) [`libpng`](../libpng/) [`freetype`](../freetype/) [`libxfce4util`](../libxfce4util/) [`curl`](../curl/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) |
| Run-time dependencies | [`cairo`](../cairo/) [`curl`](../curl/) [`ffmpegthumbnailer`](../ffmpegthumbnailer/) [`freetype`](../freetype/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`libgsf`](../libgsf/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libxfce4util`](../libxfce4util/) [`poppler`](../poppler/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tumbler`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `tumbler` (programs, shared libraries, run-time data) and `tumbler-dev` (headers, pkg-config/CMake files, static libraries; needs `tumbler`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tumbler`](https://openqnx.github.io/oss/package/x86_64/tumbler.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tumbler.html)) · [`tumbler-dev`](https://openqnx.github.io/oss/package/x86_64/tumbler-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tumbler-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tumbler` (dependencies come along); one version: `apk add tumbler=<version>` | `apk del tumbler` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tumbler` (dependencies first) | `oss-get remove tumbler` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`tumbler-dev` the same way, by its own name (`apk add tumbler-dev`, `oss-get install tumbler-dev`, by hand with its own file and list `tumbler-dev.list`); remove it before `tumbler`, which it needs.

```sh
# on the QNX target, as root
apk add tumbler tumbler-dev
apk add qnx-test-tumbler && /usr/local/bin/qnx-port-tests/test_tumbler    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del tumbler tumbler-dev qnx-test-tumbler
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tumbler.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tumbler.list
rm var/lib/manual/tumbler.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tumbler` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (47 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib dbus gdk-pixbuf libgsf ffmpegthumbnailer libpng freetype libxfce4util curl gst-plugins-base gstreamer
```

<details><summary>Full build chain (47)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`dbus`](../dbus/) [`expat`](../expat/) [`ffmpeg`](../ffmpeg/) [`ffmpegthumbnailer`](../ffmpegthumbnailer/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gst-plugins-base`](../gst-plugins-base/) [`gstreamer`](../gstreamer/) [`lame`](../lame/) [`libffi`](../libffi/) [`libgsf`](../libgsf/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libtheora`](../libtheora/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libxfce4util`](../libxfce4util/) [`libxml2`](../libxml2/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`orc`](../orc/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`x264`](../x264/) [`x265`](../x265/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.xfce.org/src/xfce/tumbler/4.20/tumbler-4.20.2.tar.bz2
mkdir -p dist src/tumbler
curl -fL -o dist/$(basename $URL) $URL
echo "aa77fd90a88b83467cd8d2b39d80e4518ba2903d2e4ca50d32d1b96996685015  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/tumbler --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/tumbler && cd build/$QNX_ARCH/tumbler
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/tumbler/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-gtk-doc \
    --disable-libgepub \
    --disable-poppler \
    --enable-ffmpeg \
    --enable-gsf \
    --enable-pixbuf-thumbnailer \
    --enable-font-thumbnailer
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Release tarball, as with the rest of Xfce -- see README hazard 74.
- Also linked at run time (found by scripts/gen-dependency-index): curl gst-plugins-base gstreamer
- The Xfce thumbnailing service.  Its plugins are what make it worth porting: the ffmpeg thumbnailer and the GSF (OLE2/ZIP document) one both have their backing libraries staged already.  No poppler (PDF) or libgepub here -- not ported -- and no systemd login handling.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tumbler`.

### 5. What it installs

98 files under `/usr/local`: 3 shared-library entries, 16 headers.

```
/usr/local/lib/libtumbler-1.so
/usr/local/lib/libtumbler-1.so.0
/usr/local/lib/libtumbler-1.so.0.0.0
```

The complete list is `stage/<arch>/.manifest/tumbler` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tumbler
ls dists/8.0/*/ | grep '^tumbler-'
```

This writes `tumbler-<ver>-r0.tar.gz` (run time) and `tumbler-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tumbler
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tumbler-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tumbler-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tumbler`](../../tests/src/) links tumbler the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tumbler`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tumbler
/usr/local/bin/qnx-port-tests/test_tumbler
```

```
== tumbler ==
  ok   ...
PASS tumbler
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tumbler` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tumbler`](../../tests/src/) -- a program linked against tumbler the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - source PNG written to /tmp
   - thumbnailer provider plugins loaded
   - a thumbnailer for image/png on file:// URIs
   - XDG cache plugin loaded
   - cache has the 'normal' flavour
   - tumbler_file_info_load
   - no thumbnail yet: needs update
   - thumbnailer reported ready
   - thumbnail at $XDG_CACHE_HOME/thumbnails/normal/<md5(uri)>.png
   - thumbnail decodes
   - scaled to 128 wide, aspect kept
   - Thumb::URI names the source
   - colours kept: red left, blue right
   - after thumbnailing: up to date

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | tumbler 4.20.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/tumbler-4.20.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | tumbler 4.20.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/tumbler-4.20.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/tumbler-4.20.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r0 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/aarch64le/tumbler-4.20.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r1 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/tumbler-4.20.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r2 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/tumbler-4.20.2-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/tumbler-4.20.2-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r4 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/tumbler-4.20.2-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r5 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/tumbler-4.20.2-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | tumbler 4.20.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/tumbler-4.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | tumbler 4.20.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/tumbler-4.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/tumbler-4.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r0 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/x86_64/tumbler-4.20.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/tumbler-4.20.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r2 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/tumbler-4.20.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/tumbler-4.20.2-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r4 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/tumbler-4.20.2-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tumbler 4.20.2-r5 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/tumbler-4.20.2-r5.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.20.2**. Kept from earlier: `4.20.0` ([recipe and patches](versions/4.20.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tumbler=<version>`), sources in `ported/tumbler/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tumbler`; port one with `scripts/port-update tumbler`.

<details><summary>recipe.sh</summary>

```bash
VERSION=4.20.2
# Release tarball, as with the rest of Xfce -- see README hazard 74.
TARBALL=https://archive.xfce.org/src/xfce/tumbler/4.20/tumbler-4.20.2.tar.bz2
SHA256=aa77fd90a88b83467cd8d2b39d80e4518ba2903d2e4ca50d32d1b96996685015
# Also linked at run time (found by scripts/gen-dependency-index): curl gst-plugins-base gstreamer
DEPS="glib dbus gdk-pixbuf libgsf ffmpegthumbnailer libpng freetype libxfce4util curl gst-plugins-base gstreamer"
BUILDSYS=autotools
# The Xfce thumbnailing service.  Its plugins are what make it worth porting:
# the ffmpeg thumbnailer and the GSF (OLE2/ZIP document) one both have their
# backing libraries staged already.  No poppler (PDF) or libgepub here -- not
# ported -- and no systemd login handling.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-gtk-doc
                  --disable-libgepub --disable-poppler
                  --enable-ffmpeg --enable-gsf --enable-pixbuf-thumbnailer
                  --enable-font-thumbnailer )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
