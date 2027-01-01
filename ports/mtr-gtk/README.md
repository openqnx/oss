# mtr-gtk 0.97

> Window (GTK 3) for the mtr network diagnostic tool

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`gtk3`](../gtk3/) [`glib`](../glib/) [`jansson`](../jansson/) [`ncurses`](../ncurses/) [`mtr`](../mtr/) |
| Run-time dependencies | [`at-spi2-core`](../at-spi2-core/) [`cairo`](../cairo/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`jansson`](../jansson/) [`ncurses`](../ncurses/) [`pango`](../pango/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mtr_gtk`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `mtr-gtk`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mtr-gtk`](https://openqnx.github.io/oss/package/x86_64/mtr-gtk.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mtr-gtk.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mtr-gtk` (dependencies come along); one version: `apk add mtr-gtk=<version>` | `apk del mtr-gtk` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mtr-gtk` (dependencies first) | `oss-get remove mtr-gtk` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-mtr-gtk && /usr/local/bin/qnx-port-tests/test_mtr_gtk    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mtr-gtk qnx-test-mtr-gtk
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mtr-gtk.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mtr-gtk.list
rm var/lib/manual/mtr-gtk.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mtr-gtk` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (60 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gtk3 glib jansson ncurses mtr
```

<details><summary>Full build chain (60)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`jansson`](../jansson/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`mtr`](../mtr/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mtr-gtk; B=build/$QNX_ARCH/mtr-gtk; mkdir -p $B
```

```bash
do_build() { grep -q '^#define HAVE_GTK3 1' "$B/config.h" && make -C "$B" -j"$(nproc)" mtr; }
```

```bash
do_install() {
  local d="$STAGE$PREFIX"
  install -d "$d/bin" "$d/share/applications" "$d/share/icons/hicolor/48x48/apps"
  install -m755 "$B/mtr" "$d/bin/xmtr" || return 1
  sed 's/^Exec=mtr --gtk/Exec=xmtr/' "$S/data/mtr.desktop" > "$d/share/applications/xmtr.desktop"
  grep -q '^Exec=xmtr$' "$d/share/applications/xmtr.desktop" || return 1
  install -m644 "$S/img/mtr.png" "$d/share/icons/hicolor/48x48/apps/mtr.png"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mtr-gtk: the GTK 3 window of mtr, as the program xmtr. A package of its own, as the distributions do it: one mtr with both would pull GTK into every terminal system, and it would open the window instead of the terminal screen whenever a display is there.
- The mtr component's source tree is shared (its patches are applied there).
- mtr-packet, which sends the probes, and the manual pages are in mtr.
- See ports/mtr for the ncurses headers and the wide-character functions.
- Only what mtr does not install; the menu entry starts xmtr.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mtr-gtk`.

### 5. What it installs

3 files under `/usr/local`, 1 programs.

```
/usr/local/bin/xmtr
```

The complete list is `stage/<arch>/.manifest/mtr-gtk` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mtr-gtk
ls dists/8.0/*/ | grep '^mtr-gtk-'
```

This writes `mtr-gtk-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mtr-gtk
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mtr-gtk-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mtr-gtk-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mtr_gtk`](../../tests/src/) links mtr-gtk the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mtr-gtk`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mtr-gtk
/usr/local/bin/qnx-port-tests/test_mtr_gtk
```

```
== mtr-gtk ==
  ok   ...
PASS mtr-gtk
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mtr_gtk` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mtr_gtk`](../../tests/src/) -- a program linked against mtr-gtk the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: 0.97
   - --help: the window is built in
   - report through mtr-packet
   - menu entry and icon
   - window: up for 6 s

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr-gtk 0.97-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mtr-gtk-0.97-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr-gtk 0.97-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/mtr-gtk-0.97-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr-gtk 0.97-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mtr-gtk-0.97-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mtr-gtk 0.97-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/mtr-gtk-0.97-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.97**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mtr-gtk=<version>`), sources in `ported/mtr-gtk/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mtr-gtk`; port one with `scripts/port-update mtr-gtk`.

<details><summary>recipe.sh</summary>

```bash
# mtr-gtk: the GTK 3 window of mtr, as the program xmtr.
# A package of its own, as the distributions do it: one mtr with both would
# pull GTK into every terminal system, and it would open the window instead of
# the terminal screen whenever a display is there.
VERSION=0.97
# The mtr component's source tree is shared (its patches are applied there).
SRCROOT="$SRC_DIR/mtr"
DEPS="gtk3 glib jansson ncurses mtr"
# mtr-packet, which sends the probes, and the manual pages are in mtr.
RUNTIME_DEPS="mtr"
BUILDSYS=autotools
# See ports/mtr for the ncurses headers and the wide-character functions.
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -D_XOPEN_SOURCE_EXTENDED=1 -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
CONF_ARGS_EXTRA=( --with-gtk --sbindir="$PREFIX/bin" --disable-bash-completion )
do_build() { grep -q '^#define HAVE_GTK3 1' "$B/config.h" && make -C "$B" -j"$(nproc)" mtr; }
# Only what mtr does not install; the menu entry starts xmtr.
do_install() {
  local d="$STAGE$PREFIX"
  install -d "$d/bin" "$d/share/applications" "$d/share/icons/hicolor/48x48/apps"
  install -m755 "$B/mtr" "$d/bin/xmtr" || return 1
  sed 's/^Exec=mtr --gtk/Exec=xmtr/' "$S/data/mtr.desktop" > "$d/share/applications/xmtr.desktop"
  grep -q '^Exec=xmtr$' "$d/share/applications/xmtr.desktop" || return 1
  install -m644 "$S/img/mtr.png" "$d/share/icons/hicolor/48x48/apps/mtr.png"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
