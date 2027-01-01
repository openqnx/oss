# wvkbd 0.21.1

> On-screen keyboard for wlroots compositors (labwc): layer-shell panel, virtual keyboard

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/jjsullivan5196/wvkbd.git (tag `v0.21.1`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`libxkbcommon`](../libxkbcommon/) [`cairo`](../cairo/) [`pango`](../pango/) [`linux-headers-input-codes`](../linux-headers-input-codes/) |
| Run-time dependencies | [`cairo`](../cairo/) [`gettext`](../gettext/) [`glib`](../glib/) [`harfbuzz`](../harfbuzz/) [`libxkbcommon`](../libxkbcommon/) [`pango`](../pango/) [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_wvkbd`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `wvkbd` (programs, shared libraries, run-time data) and `wvkbd-dev` (headers, pkg-config/CMake files, static libraries; needs `wvkbd`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`wvkbd`](https://openqnx.github.io/oss/package/x86_64/wvkbd.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wvkbd.html)) · [`wvkbd-dev`](https://openqnx.github.io/oss/package/x86_64/wvkbd-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wvkbd-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add wvkbd` (dependencies come along); one version: `apk add wvkbd=<version>` | `apk del wvkbd` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install wvkbd` (dependencies first) | `oss-get remove wvkbd` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`wvkbd-dev` the same way, by its own name (`apk add wvkbd-dev`, `oss-get install wvkbd-dev`, by hand with its own file and list `wvkbd-dev.list`); remove it before `wvkbd`, which it needs.

```sh
# on the QNX target, as root
apk add wvkbd wvkbd-dev
apk add qnx-test-wvkbd && /usr/local/bin/qnx-port-tests/test_wvkbd    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del wvkbd wvkbd-dev qnx-test-wvkbd
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/wvkbd.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/wvkbd.list
rm var/lib/manual/wvkbd.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild wvkbd` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (45 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild wayland wayland-protocols libxkbcommon cairo pango linux-headers-input-codes
```

<details><summary>Full build chain (45)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`linux-headers-input-codes`](../linux-headers-input-codes/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.21.1 --recurse-submodules --shallow-submodules \
    https://github.com/jjsullivan5196/wvkbd.git src/wvkbd
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/wvkbd; B=build/$QNX_ARCH/wvkbd; mkdir -p $B
```

```bash
do_build() {
  local l pk="wayland-client xkbcommon pangocairo" ver
  ver=$(sed -n 's/^VERSION *= *//p' "$S/config.mk")
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  mkdir -p "$B/qnx-bin" && ln -sf "$_wls" "$B/qnx-bin/wayland-scanner" || return 1
  for l in mobintl deskintl; do
    PATH="$B/qnx-bin:$PATH" make -C "$B" LAYOUT=$l CC="qcc -V$QCC_TARGET" "wvkbd-$l" \
      CFLAGS="-O2 -std=gnu99 -Wall -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS -DVERSION=\\\"$ver\\\" -DWITH_WAYLAND_SHM \
              -DLAYOUT=\\\"layout.$l.h\\\" -DKEYMAP=\\\"keymap.$l.h\\\" -I$STAGE$PREFIX/include \
              $($PKG_CONFIG --cflags $pk)" \
      LDFLAGS="$($PKG_CONFIG --libs $pk) -L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lm -lsignalfd -lepoll -lsocket" \
      || return 1
  done
}
```

```bash
do_install() {
  install -Dm755 "$B/wvkbd-mobintl" "$STAGE$PREFIX/bin/wvkbd-mobintl" &&
  install -Dm755 "$B/wvkbd-deskintl" "$STAGE$PREFIX/bin/wvkbd-deskintl" &&
  install -Dm644 "$S/README.md" "$STAGE$PREFIX/share/doc/wvkbd/README.md"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- wvkbd: an on-screen keyboard for wlroots compositors (labwc) -- a layer-shell panel at the bottom of the screen that types through the virtual-keyboard protocol (zwp_virtual_keyboard_v1), for a touch screen with no keyboard (the Raspberry Pi touch displays). Two layouts are installed: wvkbd-mobintl (phone-style layers: letters, numbers, symbols, cyrillic, arabic, ... switched on the keyboard) and wvkbd-deskintl (a full desktop layout). Signals: SIGUSR1 hides it, SIGUSR2 shows it, SIGRTMIN toggles it (for a panel button: pkill -RTMIN wvkbd-mobintl).
- linux-headers-input-codes: <linux/input-event-codes.h> (the key codes it sends).
- A font for the key labels; the compositor must offer layer-shell and the virtual keyboard (labwc does).
- Upstream's Makefile, driven from here: the protocol code is generated by the build machine's wayland-scanner (hosttools); the flags are given on the make command line, so they replace the Makefile's own -- which link -lutil and -lrt, two Linux libraries QNX does not have (shm_open is in QNX's libc). QNX keeps epoll and signalfd, which wvkbd uses for its event loop and its hide/show signals, in libepoll and libsignalfd (and the socket calls in libsocket). No man page: it is written in scdoc, which is not a build tool here. $QNX_PREFIX_MAP_FLAGS keeps build paths out of the binaries.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH wvkbd`.

### 5. What it installs

3 files under `/usr/local`, 2 programs.

```
/usr/local/bin/wvkbd-deskintl
/usr/local/bin/wvkbd-mobintl
```

The complete list is `stage/<arch>/.manifest/wvkbd` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa wvkbd
ls dists/8.0/*/ | grep '^wvkbd-'
```

This writes `wvkbd-<ver>-r0.tar.gz` (run time) and `wvkbd-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add wvkbd
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/wvkbd-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/wvkbd-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_wvkbd`](../../tests/src/) links wvkbd the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-wvkbd`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-wvkbd
/usr/local/bin/qnx-port-tests/test_wvkbd
```

```
== wvkbd ==
  ok   ...
PASS wvkbd
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_wvkbd` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_wvkbd`](../../tests/src/) -- a program linked against wvkbd the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - wvkbd-… --version: …
   - wvkbd-… --help (options, --hidden/SIGUSR2)
   - labwc up (headless)
   - wvkbd-mobintl drew its panel at the bottom (corner pixel green)
   - the top of the screen is not covered (…)
   - running with layer-shell and the virtual keyboard manager
   - SIGUSR1 hid it (corner '…')
   - SIGUSR2 showed it again
   - SIGRTMIN toggled it off
   - SIGRTMIN toggled it on
   - SIGTERM ended it
   - panel gone after it ended
   - --hidden: running, nothing drawn
   - --hidden then SIGUSR2: shown
   - wvkbd-deskintl (desktop layout) drawn
   - wvkbd-mobintl runs on labwc
   - labwc still running

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wvkbd 0.21.1-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/wvkbd-0.21.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wvkbd 0.21.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/wvkbd-0.21.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wvkbd 0.21.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/wvkbd-0.21.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wvkbd 0.21.1-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/wvkbd-0.21.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wvkbd 0.21.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/wvkbd-0.21.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wvkbd 0.21.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/wvkbd-0.21.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.21.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add wvkbd=<version>`), sources in `ported/wvkbd/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates wvkbd`; port one with `scripts/port-update wvkbd`.

<details><summary>recipe.sh</summary>

```bash
# wvkbd: an on-screen keyboard for wlroots compositors (labwc) -- a
# layer-shell panel at the bottom of the screen that types through the
# virtual-keyboard protocol (zwp_virtual_keyboard_v1), for a touch screen with
# no keyboard (the Raspberry Pi touch displays). Two layouts are installed:
# wvkbd-mobintl (phone-style layers: letters, numbers, symbols, cyrillic,
# arabic, ... switched on the keyboard) and wvkbd-deskintl (a full desktop
# layout). Signals: SIGUSR1 hides it, SIGUSR2 shows it, SIGRTMIN toggles it
# (for a panel button: pkill -RTMIN wvkbd-mobintl).
VERSION=0.21.1; GIT=https://github.com/jjsullivan5196/wvkbd.git; REF=v0.21.1
# linux-headers-input-codes: <linux/input-event-codes.h> (the key codes it sends).
DEPS="wayland wayland-protocols libxkbcommon cairo pango linux-headers-input-codes"
# A font for the key labels; the compositor must offer layer-shell and the
# virtual keyboard (labwc does).
RUNTIME_DEPS="font-dejavu"
BUILDSYS=custom
# Upstream's Makefile, driven from here: the protocol code is generated by the
# build machine's wayland-scanner (hosttools); the flags are given on the make
# command line, so they replace the Makefile's own -- which link -lutil and
# -lrt, two Linux libraries QNX does not have (shm_open is in QNX's libc).
# QNX keeps epoll and signalfd, which wvkbd uses for its event loop and its
# hide/show signals, in libepoll and libsignalfd (and the socket calls in
# libsocket). No man page: it is written in scdoc, which is not a build tool
# here. $QNX_PREFIX_MAP_FLAGS keeps build paths out of the binaries.
_wls="$WS/hosttools/bin/wayland-scanner"; [ -x "$_wls" ] || _wls=$(command -v wayland-scanner)
do_build() {
  local l pk="wayland-client xkbcommon pangocairo" ver
  ver=$(sed -n 's/^VERSION *= *//p' "$S/config.mk")
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  mkdir -p "$B/qnx-bin" && ln -sf "$_wls" "$B/qnx-bin/wayland-scanner" || return 1
  for l in mobintl deskintl; do
    PATH="$B/qnx-bin:$PATH" make -C "$B" LAYOUT=$l CC="qcc -V$QCC_TARGET" "wvkbd-$l" \
      CFLAGS="-O2 -std=gnu99 -Wall -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS -DVERSION=\\\"$ver\\\" -DWITH_WAYLAND_SHM \
              -DLAYOUT=\\\"layout.$l.h\\\" -DKEYMAP=\\\"keymap.$l.h\\\" -I$STAGE$PREFIX/include \
              $($PKG_CONFIG --cflags $pk)" \
      LDFLAGS="$($PKG_CONFIG --libs $pk) -L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib -lm -lsignalfd -lepoll -lsocket" \
      || return 1
  done
}
do_install() {
  install -Dm755 "$B/wvkbd-mobintl" "$STAGE$PREFIX/bin/wvkbd-mobintl" &&
  install -Dm755 "$B/wvkbd-deskintl" "$STAGE$PREFIX/bin/wvkbd-deskintl" &&
  install -Dm644 "$S/README.md" "$STAGE$PREFIX/share/doc/wvkbd/README.md"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
