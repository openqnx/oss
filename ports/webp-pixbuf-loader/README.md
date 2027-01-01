# webp-pixbuf-loader 0.2.7

> WebP image loader for gdk-pixbuf (stills and animations, read and save)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/aruiz/webp-pixbuf-loader.git (tag `0.2.7`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gdk-pixbuf`](../gdk-pixbuf/) [`libwebp`](../libwebp/) |
| Run-time dependencies | [`gdk-pixbuf`](../gdk-pixbuf/) [`glib`](../glib/) [`libwebp`](../libwebp/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_webp_pixbuf_loader`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `webp-pixbuf-loader`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`webp-pixbuf-loader`](https://openqnx.github.io/oss/package/x86_64/webp-pixbuf-loader.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/webp-pixbuf-loader.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add webp-pixbuf-loader` (dependencies come along); one version: `apk add webp-pixbuf-loader=<version>` | `apk del webp-pixbuf-loader` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install webp-pixbuf-loader` (dependencies first) | `oss-get remove webp-pixbuf-loader` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-webp-pixbuf-loader && /usr/local/bin/qnx-port-tests/test_webp_pixbuf_loader    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del webp-pixbuf-loader qnx-test-webp-pixbuf-loader
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/webp-pixbuf-loader.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/webp-pixbuf-loader.list
rm var/lib/manual/webp-pixbuf-loader.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild webp-pixbuf-loader` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (14 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gdk-pixbuf libwebp
```

<details><summary>Full build chain (14)</summary>

[`bzip2`](../bzip2/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`ncurses`](../ncurses/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.2.7 --recurse-submodules --shallow-submodules \
    https://github.com/aruiz/webp-pixbuf-loader.git src/webp-pixbuf-loader
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/webp-pixbuf-loader src/webp-pixbuf-loader \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dgdk_pixbuf_moduledir="$PREFIX/lib/gdk-pixbuf-2.0/2.10.0/loaders"
ninja -C build/$QNX_ARCH/webp-pixbuf-loader
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/webp-pixbuf-loader install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- webp-pixbuf-loader: the gdk-pixbuf loader module for WebP -- every GdkPixbuf program (GTK image views and icons, Thunar and Ristretto thumbnails, the desktop background, swaylock -i) reads WebP stills and animations, and gdk_pixbuf_save(..., "webp") writes them (quality, lossless, ICC profile). Also installs share/thumbnailers/webp-pixbuf.thumbnailer (thumbnails through gdk-pixbuf-thumbnailer).
- gdk-pixbuf: its apk trigger (APK_TRIGGERS of ports/gdk-pixbuf) adds the module to loaders.cache when this package is installed or removed.
- - the module directory on the target is given, not read from gdk-pixbuf-2.0.pc through the cross pkg-config (which can put the staging tree in front of a path variable); - the build writes no loaders.cache (the target's is written by the trigger); upstream's unit tests (t1..t_signals) are built but not installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH webp-pixbuf-loader`.

### 5. What it installs

2 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/webp-pixbuf-loader` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa webp-pixbuf-loader
ls dists/8.0/*/ | grep '^webp-pixbuf-loader-'
```

This writes `webp-pixbuf-loader-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add webp-pixbuf-loader
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/webp-pixbuf-loader-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/webp-pixbuf-loader-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_webp_pixbuf_loader`](../../tests/src/) links webp-pixbuf-loader the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-webp-pixbuf-loader`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-webp-pixbuf-loader
/usr/local/bin/qnx-port-tests/test_webp_pixbuf_loader
```

```
== webp-pixbuf-loader ==
  ok   ...
PASS webp-pixbuf-loader
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_webp_pixbuf_loader` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_webp_pixbuf_loader`](../../tests/src/) -- a program linked against webp-pixbuf-loader the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mkdtemp
   - loader module libpixbufloader-webp.so installed
   - gdk-pixbuf-query-loaders installed
   - gdk-pixbuf-query-loaders lists the module with image/webp
   - lossless WebP written with libwebp
   - gdk_pixbuf_get_file_info recognises the file
   - format name \"webp\"
   - MIME type image/webp
   - the format is writable
   - file info: 64x48
   - gdk_pixbuf_new_from_file(still.webp)
   - 64x48 with alpha
   - every pixel exactly as encoded (lossless, incl. alpha 128)
   - loaded at a scale: 16x16
   - GdkPixbufLoader(\"webp\") fed in 100-byte chunks: same image
   - gdk_pixbuf_save(webp, quality 100, icc-profile)
   - the saved file reads back as 64x48
   - lossy quality 100: the four quadrant colours within 12 levels
   - the ICC profile comes back (option icc-profile)
   - save_to_buffer: a RIFF/WEBP stream
   - quality 101 is refused with an error
   - two-frame animated WebP written with WebPAnimEncoder
   - gdk_pixbuf_animation_new_from_file(anim.webp)
   - it is an animation, not a still
   - frame 1 is red
   - ... and 5 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | webp-pixbuf-loader 0.2.7-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/webp-pixbuf-loader-0.2.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | webp-pixbuf-loader 0.2.7-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/webp-pixbuf-loader-0.2.7-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | webp-pixbuf-loader 0.2.7-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/webp-pixbuf-loader-0.2.7-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | webp-pixbuf-loader 0.2.7-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/webp-pixbuf-loader-0.2.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | webp-pixbuf-loader 0.2.7-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/webp-pixbuf-loader-0.2.7-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.2.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add webp-pixbuf-loader=<version>`), sources in `ported/webp-pixbuf-loader/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates webp-pixbuf-loader`; port one with `scripts/port-update webp-pixbuf-loader`.

<details><summary>recipe.sh</summary>

```bash
# webp-pixbuf-loader: the gdk-pixbuf loader module for WebP -- every GdkPixbuf
# program (GTK image views and icons, Thunar and Ristretto thumbnails, the
# desktop background, swaylock -i) reads WebP stills and animations, and
# gdk_pixbuf_save(..., "webp") writes them (quality, lossless, ICC profile).
# Also installs share/thumbnailers/webp-pixbuf.thumbnailer (thumbnails through
# gdk-pixbuf-thumbnailer).
VERSION=0.2.7; GIT=https://github.com/aruiz/webp-pixbuf-loader.git; REF=0.2.7
DEPS="glib gdk-pixbuf libwebp"
# gdk-pixbuf: its apk trigger (APK_TRIGGERS of ports/gdk-pixbuf) adds the module
# to loaders.cache when this package is installed or removed.
RUNTIME_DEPS="gdk-pixbuf"
BUILDSYS=meson
# - the module directory on the target is given, not read from
#   gdk-pixbuf-2.0.pc through the cross pkg-config (which can put the staging
#   tree in front of a path variable);
# - the build writes no loaders.cache (the target's is written by the trigger);
#   upstream's unit tests (t1..t_signals) are built but not installed.
MESON_ARGS_EXTRA=( -Dgdk_pixbuf_moduledir="$PREFIX/lib/gdk-pixbuf-2.0/2.10.0/loaders" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
