# mousepad 0.6.5

> Xfce text editor: tabs, syntax highlighting, search and replace (GTK 3)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.xfce.org/src/apps/mousepad/0.6/mousepad-0.6.5.tar.xz |
| SHA-256 | `21762bc8c3c4f120a4a509ce39f4a5a58dbc10e3f0da66cdc6d9a8c735fff2ac` |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gtk3`](../gtk3/) [`gtksourceview4`](../gtksourceview4/) [`libxfce4ui`](../libxfce4ui/) [`gspell`](../gspell/) |
| Run-time dependencies | [`gettext`](../gettext/) [`glib`](../glib/) [`gspell`](../gspell/) [`gtk3`](../gtk3/) [`gtksourceview4`](../gtksourceview4/) [`libxfce4ui`](../libxfce4ui/) [`pango`](../pango/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mousepad`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mousepad` (programs, shared libraries, run-time data) and `mousepad-dev` (headers, pkg-config/CMake files, static libraries; needs `mousepad`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mousepad`](https://openqnx.github.io/oss/package/x86_64/mousepad.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mousepad.html)) · [`mousepad-dev`](https://openqnx.github.io/oss/package/x86_64/mousepad-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mousepad-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mousepad` (dependencies come along); one version: `apk add mousepad=<version>` | `apk del mousepad` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mousepad` (dependencies first) | `oss-get remove mousepad` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mousepad-dev` the same way, by its own name (`apk add mousepad-dev`, `oss-get install mousepad-dev`, by hand with its own file and list `mousepad-dev.list`); remove it before `mousepad`, which it needs.

```sh
# on the QNX target, as root
apk add mousepad mousepad-dev
apk add qnx-test-mousepad && /usr/local/bin/qnx-port-tests/test_mousepad    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mousepad mousepad-dev qnx-test-mousepad
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mousepad.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mousepad.list
rm var/lib/manual/mousepad.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mousepad` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild glib gtk3 gtksourceview4 libxfce4ui gspell
```

<details><summary>Full build chain (65)</summary>

[`aspell`](../aspell/) [`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`enchant`](../enchant/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gspell`](../gspell/) [`gtk3`](../gtk3/) [`gtksourceview4`](../gtksourceview4/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xfconf`](../xfconf/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.xfce.org/src/apps/mousepad/0.6/mousepad-0.6.5.tar.xz
mkdir -p dist src/mousepad
curl -fL -o dist/$(basename $URL) $URL
echo "21762bc8c3c4f120a4a509ce39f4a5a58dbc10e3f0da66cdc6d9a8c735fff2ac  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/mousepad --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/mousepad src/mousepad \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dgtksourceview4=enabled \
      -Dpolkit=disabled \
      -Dgspell-plugin=enabled \
      -Dshortcuts-plugin=enabled \
      -Dtest-plugin=disabled
ninja -C build/$QNX_ARCH/mousepad
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/mousepad install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mousepad: the Xfce text editor (GTK 3, GtkSourceView 4) -- the plain text editor of Raspberry Pi OS's desktop: tabs, syntax highlighting, search and replace, encodings, recent files. Release series 0.6 (Xfce 4.20).
- libxfce4ui: the keyboard shortcut editor plugin. gspell: the spell check plugin.
- - GtkSourceView 4 (not 3, which is not ported); - no polkit (editing files of other users as root through pkexec: no polkit on QNX); - the gspell plugin (spell checking as you type, with a language menu): gspell over Enchant's aspell provider and the aspell-en dictionaries; - settings in GSettings (dconf in the desktop), not the keyfile backend.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mousepad`.

### 5. What it installs

73 files under `/usr/local`: 3 shared-library entries, 1 programs.

```
/usr/local/lib/libmousepad.so
/usr/local/lib/libmousepad.so.0
/usr/local/lib/libmousepad.so.0.0.0
/usr/local/bin/mousepad
```

The complete list is `stage/<arch>/.manifest/mousepad` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mousepad
ls dists/8.0/*/ | grep '^mousepad-'
```

This writes `mousepad-<ver>-r0.tar.gz` (run time) and `mousepad-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mousepad
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mousepad-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mousepad-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mousepad`](../../tests/src/) links mousepad the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mousepad`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mousepad
/usr/local/bin/qnx-port-tests/test_mousepad
```

```
== mousepad ==
  ok   ...
PASS mousepad
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mousepad` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mousepad`](../../tests/src/) -- a program linked against mousepad the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - desktop entry runs mousepad
   - schemas compile
   - --version: …
   - GTK window with a C file ran 6 s on broadway display …
   - the opened file is unchanged
   - window with the gspell plugin enabled ran 6 s (plugin loaded)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r0 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/mousepad-0.6.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r1 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/mousepad-0.6.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/mousepad-0.6.5-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/mousepad-0.6.5-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r0 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/mousepad-0.6.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/mousepad-0.6.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/mousepad-0.6.5-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mousepad 0.6.5-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/mousepad-0.6.5-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.6.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mousepad=<version>`), sources in `ported/mousepad/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mousepad`; port one with `scripts/port-update mousepad`.

<details><summary>recipe.sh</summary>

```bash
# mousepad: the Xfce text editor (GTK 3, GtkSourceView 4) -- the plain text
# editor of Raspberry Pi OS's desktop: tabs, syntax highlighting, search and
# replace, encodings, recent files. Release series 0.6 (Xfce 4.20).
VERSION=0.6.5
TARBALL=https://archive.xfce.org/src/apps/mousepad/0.6/mousepad-0.6.5.tar.xz
SHA256=21762bc8c3c4f120a4a509ce39f4a5a58dbc10e3f0da66cdc6d9a8c735fff2ac
# libxfce4ui: the keyboard shortcut editor plugin.
# gspell: the spell check plugin.
DEPS="glib gtk3 gtksourceview4 libxfce4ui gspell"
RUNTIME_DEPS="gtksourceview4 libxfce4ui gsettings-desktop-schemas"
BUILDSYS=meson
# - GtkSourceView 4 (not 3, which is not ported);
# - no polkit (editing files of other users as root through pkexec: no polkit
#   on QNX);
# - the gspell plugin (spell checking as you type, with a language menu):
#   gspell over Enchant's aspell provider and the aspell-en dictionaries;
# - settings in GSettings (dconf in the desktop), not the keyfile backend.
MESON_ARGS_EXTRA=( -Dgtksourceview4=enabled -Dpolkit=disabled -Dgspell-plugin=enabled
                   -Dshortcuts-plugin=enabled -Dtest-plugin=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
