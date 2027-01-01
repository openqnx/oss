# libshumate 1.7.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.gnome.org/GNOME/libshumate.git (tag `1.7.1`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`cairo`](../cairo/) [`sqlite`](../sqlite/) [`gtk4`](../gtk4/) [`libsoup`](../libsoup/) [`json-glib`](../json-glib/) [`protobuf-c`](../protobuf-c/) |
| Run-time dependencies | [`cairo`](../cairo/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphene`](../graphene/) [`gtk4`](../gtk4/) [`json-glib`](../json-glib/) [`libsoup`](../libsoup/) [`pango`](../pango/) [`protobuf-c`](../protobuf-c/) [`sqlite`](../sqlite/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libshumate`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libshumate` (programs, shared libraries, run-time data) and `libshumate-dev` (headers, pkg-config/CMake files, static libraries; needs `libshumate`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libshumate`](https://openqnx.github.io/oss/package/x86_64/libshumate.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libshumate.html)) · [`libshumate-dev`](https://openqnx.github.io/oss/package/x86_64/libshumate-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libshumate-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libshumate` (dependencies come along); one version: `apk add libshumate=<version>` | `apk del libshumate` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libshumate` (dependencies first) | `oss-get remove libshumate` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libshumate-dev` the same way, by its own name (`apk add libshumate-dev`, `oss-get install libshumate-dev`, by hand with its own file and list `libshumate-dev.list`); remove it before `libshumate`, which it needs.

```sh
# on the QNX target, as root
apk add libshumate libshumate-dev
apk add qnx-test-libshumate && /usr/local/bin/qnx-port-tests/test_libshumate    # its on-target test, from tests-8.0.6-<arch>-l
apk del libshumate libshumate-dev qnx-test-libshumate
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libshumate.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libshumate.list
rm var/lib/manual/libshumate.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libshumate` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (58 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib cairo sqlite gtk4 libsoup json-glib protobuf-c
```

<details><summary>Full build chain (58)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphene`](../graphene/) [`graphite2`](../graphite2/) [`gtk4`](../gtk4/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`json-glib`](../json-glib/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libpsl`](../libpsl/) [`libsoup`](../libsoup/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`protobuf-c`](../protobuf-c/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.7.1 --recurse-submodules --shallow-submodules \
    https://gitlab.gnome.org/GNOME/libshumate.git src/libshumate
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libshumate src/libshumate \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dgir=false \
      -Dvapi=false \
      -Dgtk_doc=false \
      -Ddemos=false \
      -Dsysprof=disabled
ninja -C build/$QNX_ARCH/libshumate
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libshumate install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libshumate: GTK 4 map widget (tiles, markers, vector maps) from GNOME. Ported by request; see ports/libshumate/README.md. No GObject introspection, Vala bindings or API docs (host tools the cross build lacks); no sysprof.
- GTK 4 (the widget) with cairo and glib; libsoup (tile downloads), SQLite (the tile cache), json-glib and protobuf-c (vector tiles and styles).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libshumate`.

### 5. What it installs

94 files under `/usr/local`: 3 shared-library entries, 34 headers.

```
/usr/local/lib/libshumate-1.0.so
/usr/local/lib/libshumate-1.0.so.1
/usr/local/lib/libshumate-1.0.so.1.0
```

The complete list is `stage/<arch>/.manifest/libshumate` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libshumate
ls dists/8.0/*/ | grep '^libshumate-'
```

This writes `libshumate-<ver>-r0.tar.gz` (run time) and `libshumate-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libshumate
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libshumate-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libshumate-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libshumate`](../../tests/src/) links libshumate the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libshumate`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libshumate
/usr/local/bin/qnx-port-tests/test_libshumate
```

```
== libshumate ==
  ok   ...
PASS libshumate
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libshumate` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libshumate`](../../tests/src/) -- a program linked against libshumate the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - registry with the default sources
   - OSM Mapnik source
   - source id
   - tile size 256
   - zoom levels 0..18
   - lon 0 / lat 0 is the centre of the zoom-0 tile
   - zoom 1: lon 90 is x 384
   - Mercator y and back: latitude 48.8566
   - x and back: longitude 2.3522
   - zoom 3: 8x8 tiles
   - zoom 0 at the equator: 156543 m per pixel
   - distance Paris-London 343.9 km
   - coordinate keeps its latitude

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libshumate 1.7.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libshumate-1.7.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libshumate 1.7.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libshumate-1.7.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libshumate 1.7.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libshumate-1.7.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libshumate 1.7.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/libshumate-1.7.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libshumate 1.7.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/libshumate-1.7.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libshumate 1.7.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libshumate-1.7.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.7.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libshumate=<version>`), sources in `ported/libshumate/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libshumate`; port one with `scripts/port-update libshumate`.

<details><summary>recipe.sh</summary>

```bash
# libshumate: GTK 4 map widget (tiles, markers, vector maps) from GNOME. Ported by request; see ports/libshumate/README.md.
# No GObject introspection, Vala bindings or API docs (host tools the cross build lacks); no sysprof.
VERSION=1.7.1; GIT=https://gitlab.gnome.org/GNOME/libshumate.git; REF=1.7.1
# GTK 4 (the widget) with cairo and glib; libsoup (tile downloads), SQLite
# (the tile cache), json-glib and protobuf-c (vector tiles and styles).
DEPS="glib cairo sqlite gtk4 libsoup json-glib protobuf-c"
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dgir=false -Dvapi=false -Dgtk_doc=false -Ddemos=false -Dsysprof=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
