# oss-desktop-extras 2.0

> Desktop extras: remote view of the desktop, VNC viewer, SSH, sudo

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`webrtc-screencast`](../webrtc-screencast/) [`gtk-vnc`](../gtk-vnc/) [`openssh`](../openssh/) [`sudo`](../sudo/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_oss_desktop`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `oss-desktop-extras`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`oss-desktop-extras`](https://openqnx.github.io/oss/package/x86_64/oss-desktop-extras.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/oss-desktop-extras.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add oss-desktop-extras` (dependencies come along); one version: `apk add oss-desktop-extras=<version>` | `apk del oss-desktop-extras` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install oss-desktop-extras` (dependencies first) | `oss-get remove oss-desktop-extras` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-oss-desktop && /usr/local/bin/qnx-port-tests/test_oss_desktop    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del oss-desktop-extras qnx-test-oss-desktop
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/oss-desktop-extras.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/oss-desktop-extras.list
rm var/lib/manual/oss-desktop-extras.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild oss-desktop-extras` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (72 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild webrtc-screencast gtk-vnc openssh sudo
```

<details><summary>Full build chain (72)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`graphite2`](../graphite2/) [`gtk-vnc`](../gtk-vnc/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libgcrypt`](../libgcrypt/) [`libgpg-error`](../libgpg-error/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtasn1`](../libtasn1/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcrypt`](../libxcrypt/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`openssh`](../openssh/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`sudo`](../sudo/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`webrtc`](../webrtc/) [`webrtc-screencast`](../webrtc-screencast/) [`wlr-protocols`](../wlr-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/oss-desktop-extras/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/oss-desktop-extras; B=build/$QNX_ARCH/oss-desktop-extras; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/share/oss-desktop"
  { cat "$S/share/oss-desktop/extras.list.in"; printf '%s\n' $RUNTIME_DEPS; } > "$STAGE$PREFIX/share/oss-desktop/extras.list"
  chmod 644 "$STAGE$PREFIX/share/oss-desktop/extras.list"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- oss-desktop-extras: reaching the desktop from elsewhere, and administration -- Raspberry Pi OS' rpd-wayland-extras (wayvnc, grim, squeekboard) is about the same things. webrtc-screencast shows the desktop in a web browser (view only), gtk-vnc brings gvncviewer to look at other machines, OpenSSH the remote shell and file copy, sudo for a desktop user that is not root. This component holds no program of its own: it is a meta package. Installing it installs the components below (DEPS builds them first, RUNTIME_DEPS is what the package depends on; keep the two lines the same). To add when ported (not in ports/ yet -- move a name into DEPS and RUNTIME_DEPS once ports/<name> exists and its package is verified): wayvnc                VNC server for the session (remote control, not only view) grim / a screenshot front end an on-screen keyboard (squeekboard), an input method (fcitx5 with Hangul)
- The package must hold a file to exist (qnxpkg writes no package for an empty file list): the member list, share/oss-desktop/extras.list -- the header from files/ and one member per line, written from RUNTIME_DEPS so that the list on the target is what the package depends on.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH oss-desktop-extras`.

### 5. What it installs

1 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/oss-desktop-extras` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa oss-desktop-extras
ls dists/8.0/*/ | grep '^oss-desktop-extras-'
```

This writes `oss-desktop-extras-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add oss-desktop-extras
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/oss-desktop-extras-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/oss-desktop-extras-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_oss_desktop`](../../tests/src/) links oss-desktop-extras the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-oss-desktop`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-oss-desktop
/usr/local/bin/qnx-port-tests/test_oss_desktop
```

```
== oss-desktop-extras ==
  ok   ...
PASS oss-desktop-extras
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_oss_desktop` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_oss_desktop`](../../tests/src/) -- a program linked against oss-desktop-extras the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - oss-desktop lists its 9 groups
   - apk: oss-desktop is installed
   - …: … loads (ldd)
   - …: … is executable
   - …: … is there
   - …: python3 imports …
   - apk: oss-desktop-… and its … members are installed
   - all members listed (…)
   - sh -n …
   - oss-desktop-start is executable
   - oss-desktop-start --help names --install-hook and --check
   - rc.local.sample calls oss-desktop-start

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-extras 2.0-r0 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-extras-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-applications 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-applications-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-core 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-core-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-extras 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-extras-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-preferences-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-theme 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-theme-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-utilities 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-utilities-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-graphics 2.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-graphics-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-developer 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-developer-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-flutter 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-flutter-2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/oss-desktop-preferences-2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-extras 2.0-r0 | ✅ PASS | 2026-12-03 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-extras-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-applications 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-applications-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-core 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-core-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-extras 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-extras-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-preferences-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-theme 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-theme-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-utilities 2.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-utilities-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-graphics 2.0-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-graphics-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-developer 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-developer-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-flutter 2.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-flutter-2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | oss-desktop-preferences 2.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/oss-desktop-preferences-2.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add oss-desktop-extras=<version>`), sources in `ported/oss-desktop-extras/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates oss-desktop-extras`; port one with `scripts/port-update oss-desktop-extras`.

<details><summary>recipe.sh</summary>

```bash
# oss-desktop-extras: reaching the desktop from elsewhere, and administration --
# Raspberry Pi OS' rpd-wayland-extras (wayvnc, grim, squeekboard) is about
# the same things. webrtc-screencast shows the desktop in a web browser (view
# only), gtk-vnc brings gvncviewer to look at other machines, OpenSSH the
# remote shell and file copy, sudo for a desktop user that is not root.
# This component holds no program of its own: it is a meta package. Installing
# it installs the components below (DEPS builds them first, RUNTIME_DEPS is
# what the package depends on; keep the two lines the same).
#
# To add when ported (not in ports/ yet -- move a name into DEPS and
# RUNTIME_DEPS once ports/<name> exists and its package is verified):
#   wayvnc                VNC server for the session (remote control, not only view)
#   grim / a screenshot front end
#   an on-screen keyboard (squeekboard), an input method (fcitx5 with Hangul)
VERSION=2.0
DEPS="webrtc-screencast gtk-vnc openssh sudo"
RUNTIME_DEPS="webrtc-screencast gtk-vnc openssh sudo"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/oss-desktop-extras/files/." "$SRCROOT/"; }
do_build() { :; }
# The package must hold a file to exist (qnxpkg writes no package for an empty
# file list): the member list, share/oss-desktop/extras.list -- the header
# from files/ and one member per line, written from RUNTIME_DEPS so that the
# list on the target is what the package depends on.
do_install() {
  install -d "$STAGE$PREFIX/share/oss-desktop"
  { cat "$S/share/oss-desktop/extras.list.in"; printf '%s\n' $RUNTIME_DEPS; } > "$STAGE$PREFIX/share/oss-desktop/extras.list"
  chmod 644 "$STAGE$PREFIX/share/oss-desktop/extras.list"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
