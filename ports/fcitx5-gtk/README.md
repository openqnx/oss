# fcitx5-gtk 5.1.8

> GTK 3 and GTK 4 input method modules of fcitx5, and its GObject D-Bus client library (libFcitx5GClient)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/fcitx/fcitx5-gtk.git (tag `5.1.8`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gtk3`](../gtk3/) [`gtk4`](../gtk4/) [`cairo`](../cairo/) [`pango`](../pango/) [`gdk-pixbuf`](../gdk-pixbuf/) [`graphene`](../graphene/) [`libxkbcommon`](../libxkbcommon/) [`libx11`](../libx11/) [`extra-cmake-modules`](../extra-cmake-modules/) |
| Run-time dependencies | [`at-spi2-core`](../at-spi2-core/) [`cairo`](../cairo/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphene`](../graphene/) [`gtk3`](../gtk3/) [`gtk4`](../gtk4/) [`harfbuzz`](../harfbuzz/) [`libx11`](../libx11/) [`libxkbcommon`](../libxkbcommon/) [`pango`](../pango/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fcitx5_gtk`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fcitx5-gtk` (programs, shared libraries, run-time data) and `fcitx5-gtk-dev` (headers, pkg-config/CMake files, static libraries; needs `fcitx5-gtk`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fcitx5-gtk`](https://openqnx.github.io/oss/package/x86_64/fcitx5-gtk.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcitx5-gtk.html)) · [`fcitx5-gtk-dev`](https://openqnx.github.io/oss/package/x86_64/fcitx5-gtk-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcitx5-gtk-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fcitx5-gtk` (dependencies come along); one version: `apk add fcitx5-gtk=<version>` | `apk del fcitx5-gtk` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fcitx5-gtk` (dependencies first) | `oss-get remove fcitx5-gtk` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fcitx5-gtk-dev` the same way, by its own name (`apk add fcitx5-gtk-dev`, `oss-get install fcitx5-gtk-dev`, by hand with its own file and list `fcitx5-gtk-dev.list`); remove it before `fcitx5-gtk`, which it needs.

```sh
# on the QNX target, as root
apk add fcitx5-gtk fcitx5-gtk-dev
apk add qnx-test-fcitx5-gtk && /usr/local/bin/qnx-port-tests/test_fcitx5_gtk    # its on-target test, from tests-8.0.6-<arch>
apk del fcitx5-gtk fcitx5-gtk-dev qnx-test-fcitx5-gtk
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fcitx5-gtk.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fcitx5-gtk.list
rm var/lib/manual/fcitx5-gtk.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fcitx5-gtk` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (64 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gtk3 gtk4 cairo pango gdk-pixbuf graphene libxkbcommon libx11 extra-cmake-modules
```

<details><summary>Full build chain (64)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`expat`](../expat/) [`extra-cmake-modules`](../extra-cmake-modules/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphene`](../graphene/) [`graphite2`](../graphite2/) [`gtk3`](../gtk3/) [`gtk4`](../gtk4/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 5.1.8 --recurse-submodules --shallow-submodules \
    https://github.com/fcitx/fcitx5-gtk.git src/fcitx5-gtk
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/fcitx5-gtk -B build/$QNX_ARCH/fcitx5-gtk -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DENABLE_GTK2_IM_MODULE=OFF \
      -DENABLE_GTK3_IM_MODULE=ON \
      -DENABLE_GTK4_IM_MODULE=ON \
      -DENABLE_GIR=OFF \
      -DGLIB_GENMARSHAL=$STAGE$PREFIX/bin/glib-genmarshal
cmake --build build/$QNX_ARCH/fcitx5-gtk -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/fcitx5-gtk
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fcitx5-gtk: fcitx5's input method modules for GTK 3 and GTK 4 (GTK_IM_MODULE=fcitx) and libFcitx5GClient, the GObject client of fcitx5's D-Bus front end they are built on. With the module a GTK program talks to fcitx5 itself -- on Wayland as well as on X11 -- and draws the candidate window in its own process, next to the text cursor; without it a GTK program on Wayland reaches fcitx5 through the compositor (text-input-v3).
- extra-cmake-modules: build time only. libx11: GTK 3 here has the X11 backend, and the module then positions its window through Xlib.
- The modules are clients of the fcitx5 daemon (over the session bus).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fcitx5-gtk`.

### 5. What it installs

14 files under `/usr/local`: 3 shared-library entries, 2 programs, 2 headers.

```
/usr/local/lib/libFcitx5GClient.so
/usr/local/lib/libFcitx5GClient.so.2
/usr/local/lib/libFcitx5GClient.so.5.1.8
/usr/local/bin/fcitx5-gtk3-immodule-probing
/usr/local/bin/fcitx5-gtk4-immodule-probing
```

The complete list is `stage/<arch>/.manifest/fcitx5-gtk` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fcitx5-gtk
ls dists/8.0/*/ | grep '^fcitx5-gtk-'
```

This writes `fcitx5-gtk-<ver>-r0.tar.gz` (run time) and `fcitx5-gtk-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fcitx5-gtk
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fcitx5-gtk-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fcitx5-gtk-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fcitx5_gtk`](../../tests/src/) links fcitx5-gtk the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fcitx5-gtk`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fcitx5-gtk
/usr/local/bin/qnx-port-tests/test_fcitx5_gtk
```

```
== fcitx5-gtk ==
  ok   ...
PASS fcitx5-gtk
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fcitx5_gtk` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fcitx5_gtk`](../../tests/src/) -- a program linked against fcitx5-gtk the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the GTK 3 module im-fcitx5.so is installed
   - gtk-query-immodules-3.0 loads it and lists the ids fcitx and fcitx5
   - the GTK 4 module is installed
   - the GTK 4 module loads
   - and has the GIO module entry point g_io_im_fcitx5_load
   - temporary directory
   - a private session bus is up
   - fcitx_g_client_new
   - without fcitx5 on the bus the client is not valid
   - fcitx5 starts (D-Bus front end only, no display)
   - the client finds fcitx5 on the bus and connects
   - the client is valid
   - its input context has a UUID
   - with the keyboard active the key a is not taken
   - Control+space is taken (the trigger key)
   - hangul takes the key r
   - the preedit \xe3\x84\xb1 arrives
   - r k: the preedit \xea\xb0\x80 arrives
   - Space: \xea\xb0\x80 is committed to the client

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-gtk 5.1.8-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-gtk-5.1.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-gtk 5.1.8-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-gtk-5.1.8-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-gtk 5.1.8-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-gtk-5.1.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-gtk 5.1.8-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-gtk-5.1.8-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.1.8**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fcitx5-gtk=<version>`), sources in `ported/fcitx5-gtk/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fcitx5-gtk`; port one with `scripts/port-update fcitx5-gtk`.

<details><summary>recipe.sh</summary>

```bash
# fcitx5-gtk: fcitx5's input method modules for GTK 3 and GTK 4
# (GTK_IM_MODULE=fcitx) and libFcitx5GClient, the GObject client of fcitx5's
# D-Bus front end they are built on. With the module a GTK program talks to
# fcitx5 itself -- on Wayland as well as on X11 -- and draws the candidate
# window in its own process, next to the text cursor; without it a GTK program
# on Wayland reaches fcitx5 through the compositor (text-input-v3).
VERSION=5.1.8; GIT=https://github.com/fcitx/fcitx5-gtk.git; REF=5.1.8
# extra-cmake-modules: build time only. libx11: GTK 3 here has the X11
# backend, and the module then positions its window through Xlib.
DEPS="glib gtk3 gtk4 cairo pango gdk-pixbuf graphene libxkbcommon libx11 extra-cmake-modules"
# The modules are clients of the fcitx5 daemon (over the session bus).
RUNTIME_DEPS="fcitx5"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  # No GTK 2 here. No GObject introspection data (FcitxG-1.0.gir/.typelib):
  # g-ir-scanner runs the library it scans, which a cross build cannot do.
  -DENABLE_GTK2_IM_MODULE=OFF -DENABLE_GTK3_IM_MODULE=ON -DENABLE_GTK4_IM_MODULE=ON -DENABLE_GIR=OFF
  # glib-genmarshal (a Python script) is looked up by the path glib's
  # pkg-config file gives, which is in the staging tree's bin -- where the
  # toolchain lets CMake find no program, since everything else there is a
  # QNX binary. Named outright.
  -DGLIB_GENMARSHAL=$STAGE$PREFIX/bin/glib-genmarshal )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
