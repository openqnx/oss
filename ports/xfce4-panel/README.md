# xfce4-panel 4.20.9

> Xfce panel with launchers, menus and workspace switcher

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.xfce.org/src/xfce/xfce4-panel/4.20/xfce4-panel-4.20.9.tar.bz2 |
| SHA-256 | `eb73df143602e8694c40b75bf7161427803d417b15e7503d894b6370c71b0421` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gtk3`](../gtk3/) [`libxfce4util`](../libxfce4util/) [`libxfce4ui`](../libxfce4ui/) [`xfconf`](../xfconf/) [`garcon`](../garcon/) [`exo`](../exo/) [`libxfce4windowing`](../libxfce4windowing/) [`gtk-layer-shell`](../gtk-layer-shell/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) |
| Run-time dependencies | [`at-spi2-core`](../at-spi2-core/) [`cairo`](../cairo/) [`exo`](../exo/) [`garcon`](../garcon/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gtk-layer-shell`](../gtk-layer-shell/) [`gtk3`](../gtk3/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`libxfce4windowing`](../libxfce4windowing/) [`pango`](../pango/) [`wayland`](../wayland/) [`xfconf`](../xfconf/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xfce4_panel`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xfce4-panel` (programs, shared libraries, run-time data) and `xfce4-panel-dev` (headers, pkg-config/CMake files, static libraries; needs `xfce4-panel`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xfce4-panel`](https://openqnx.github.io/oss/package/x86_64/xfce4-panel.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xfce4-panel.html)) · [`xfce4-panel-dev`](https://openqnx.github.io/oss/package/x86_64/xfce4-panel-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xfce4-panel-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xfce4-panel` (dependencies come along); one version: `apk add xfce4-panel=<version>` | `apk del xfce4-panel` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xfce4-panel` (dependencies first) | `oss-get remove xfce4-panel` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xfce4-panel-dev` the same way, by its own name (`apk add xfce4-panel-dev`, `oss-get install xfce4-panel-dev`, by hand with its own file and list `xfce4-panel-dev.list`); remove it before `xfce4-panel`, which it needs.

```sh
# on the QNX target, as root
apk add xfce4-panel xfce4-panel-dev
apk add qnx-test-xfce4-panel && /usr/local/bin/qnx-port-tests/test_xfce4_panel    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xfce4-panel xfce4-panel-dev qnx-test-xfce4-panel
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xfce4-panel.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xfce4-panel.list
rm var/lib/manual/xfce4-panel.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xfce4-panel` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (65 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gtk3 libxfce4util libxfce4ui xfconf garcon exo libxfce4windowing gtk-layer-shell wayland wayland-protocols
```

<details><summary>Full build chain (65)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`exo`](../exo/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`garcon`](../garcon/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gtk-layer-shell`](../gtk-layer-shell/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`libxfce4windowing`](../libxfce4windowing/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xfconf`](../xfconf/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.xfce.org/src/xfce/xfce4-panel/4.20/xfce4-panel-4.20.9.tar.bz2
mkdir -p dist src/xfce4-panel
curl -fL -o dist/$(basename $URL) $URL
echo "eb73df143602e8694c40b75bf7161427803d417b15e7503d894b6370c71b0421  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/xfce4-panel --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/xfce4-panel && cd build/$QNX_ARCH/xfce4-panel
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
WAYLAND_SCANNER="$WS/hosttools/bin/wayland-scanner" \
GLIB_COMPILE_RESOURCES=/usr/bin/glib-compile-resources \
$OLDPWD/src/xfce4-panel/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-gtk-doc \
    --disable-introspection \
    --disable-vala \
    --disable-x11 \
    --enable-wayland \
    --enable-gtk-layer-shell
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Release tarball, as for every Xfce package here -- see README hazard 74.
- Wayland only, matching libxfce4windowing, which was built --disable-x11: the panel's X11 half needs libwnck, and libwnck's window tracking is X11 through and through.  gtk-layer-shell is what lets the panel anchor itself to a screen edge under a wlroots-style compositor. glib-compile-resources runs at build time: the build host's, not the staged QNX one that gio-2.0.pc names (4.20.x asks pkg-config for it).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xfce4-panel`.

### 5. What it installs

209 files under `/usr/local`: 3 shared-library entries, 4 programs, 10 headers.

```
/usr/local/lib/libxfce4panel-2.0.so
/usr/local/lib/libxfce4panel-2.0.so.4
/usr/local/lib/libxfce4panel-2.0.so.4.0.0
/usr/local/bin/xfce4-panel
/usr/local/bin/xfce4-popup-applicationsmenu
/usr/local/bin/xfce4-popup-directorymenu
/usr/local/bin/xfce4-popup-windowmenu
```

The complete list is `stage/<arch>/.manifest/xfce4-panel` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xfce4-panel
ls dists/8.0/*/ | grep '^xfce4-panel-'
```

This writes `xfce4-panel-<ver>-r0.tar.gz` (run time) and `xfce4-panel-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xfce4-panel
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xfce4-panel-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xfce4-panel-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xfce4_panel`](../../tests/src/) links xfce4-panel the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xfce4-panel`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xfce4-panel
/usr/local/bin/qnx-port-tests/test_xfce4_panel
```

```
== xfce4-panel ==
  ok   ...
PASS xfce4-panel
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xfce4_panel` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xfce4_panel`](../../tests/src/) -- a program linked against xfce4-panel the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - libxfce4panel 4.20.9
   - libxfce4panel_check_version
   - xfconf channel name xfce4-panel
   - XfcePanelPluginMode enum: deskbar
   - XfceScreenPosition enum: floating-v
   - XfcePanelPlugin has its 14 documented properties
   - all 11 plugins: .desktop -> module -> xfce_panel_module_init registers an XfcePanelPlugin type
   - default panel layout (xfconf XML) installed
   - scratch directory
   - xfce4-panel --version: 4.20.9
   - xfce4-panel --help lists --preferences, --add
   - XfceArrowButton: arrow up
   - XfceArrowButton: set arrow left, blinking
   - gtk_init_check on the headless display
   - without a display xfce4-panel stops at the display probe

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | xfce4-panel 4.20.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/xfce4-panel-4.20.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | xfce4-panel 4.20.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/xfce4-panel-4.20.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-panel-4.20.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.8-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-panel-4.20.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.8-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-panel-4.20.8-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.8-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-panel-4.20.8-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.9-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-panel-4.20.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.9-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-panel-4.20.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.9-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-panel-4.20.9-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | xfce4-panel 4.20.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/xfce4-panel-4.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | xfce4-panel 4.20.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/xfce4-panel-4.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/xfce4-panel-4.20.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.8-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/xfce4-panel-4.20.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.8-r1 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/xfce4-panel-4.20.8-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.8-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/xfce4-panel-4.20.8-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.9-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/xfce4-panel-4.20.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.9-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/xfce4-panel-4.20.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-panel 4.20.9-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xfce4-panel-4.20.9-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.20.9**. Kept from earlier: `4.20.0` ([recipe and patches](versions/4.20.0/)), `4.20.8` ([recipe and patches](versions/4.20.8/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xfce4-panel=<version>`), sources in `ported/xfce4-panel/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xfce4-panel`; port one with `scripts/port-update xfce4-panel`.

<details><summary>recipe.sh</summary>

```bash
VERSION=4.20.9
# Release tarball, as for every Xfce package here -- see README hazard 74.
TARBALL=https://archive.xfce.org/src/xfce/xfce4-panel/4.20/xfce4-panel-4.20.9.tar.bz2
SHA256=eb73df143602e8694c40b75bf7161427803d417b15e7503d894b6370c71b0421
DEPS="glib gtk3 libxfce4util libxfce4ui xfconf garcon exo libxfce4windowing gtk-layer-shell wayland wayland-protocols"
BUILDSYS=autotools
# Wayland only, matching libxfce4windowing, which was built --disable-x11: the
# panel's X11 half needs libwnck, and libwnck's window tracking is X11 through
# and through.  gtk-layer-shell is what lets the panel anchor itself to a screen
# edge under a wlroots-style compositor.
# glib-compile-resources runs at build time: the build host's, not the staged QNX
# one that gio-2.0.pc names (4.20.x asks pkg-config for it).
CONF_ENV=( WAYLAND_SCANNER="$WS/hosttools/bin/wayland-scanner" GLIB_COMPILE_RESOURCES=/usr/bin/glib-compile-resources )
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-gtk-doc
                  --disable-introspection --disable-vala --disable-x11
                  --enable-wayland --enable-gtk-layer-shell )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
