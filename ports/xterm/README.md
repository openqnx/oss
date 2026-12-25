# xterm 415

> Terminal emulator for the X Window System

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://invisible-island.net/archives/xterm/xterm-415.tgz |
| SHA-256 | `e49e735169ce84f1f9e389f5e84862740f0cc98711bb81f6b9260e41990bd989` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`libx11`](../libx11/) [`libxt`](../libxt/) [`libxmu`](../libxmu/) [`libxaw`](../libxaw/) [`libxpm`](../libxpm/) [`libxft`](../libxft/) [`libxext`](../libxext/) [`libxrender`](../libxrender/) [`libxinerama`](../libxinerama/) [`libice`](../libice/) [`libsm`](../libsm/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`ncurses`](../ncurses/) [`xorgproto`](../xorgproto/) |
| Run-time dependencies | [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`libice`](../libice/) [`libx11`](../libx11/) [`libxaw`](../libxaw/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxinerama`](../libxinerama/) [`libxmu`](../libxmu/) [`libxpm`](../libxpm/) [`libxt`](../libxt/) [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xterm`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `xterm` (programs, shared libraries, run-time data) and `xterm-dev` (headers, pkg-config/CMake files, static libraries; needs `xterm`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xterm`](https://openqnx.github.io/oss/package/x86_64/xterm.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xterm.html)) · [`xterm-dev`](https://openqnx.github.io/oss/package/x86_64/xterm-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xterm-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xterm` (dependencies come along); one version: `apk add xterm=<version>` | `apk del xterm` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xterm` (dependencies first) | `oss-get remove xterm` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`xterm-dev` the same way, by its own name (`apk add xterm-dev`, `oss-get install xterm-dev`, by hand with its own file and list `xterm-dev.list`); remove it before `xterm`, which it needs.

```sh
# on the QNX target, as root
apk add xterm xterm-dev
apk add qnx-test-xterm && /usr/local/bin/qnx-port-tests/test_xterm    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del xterm xterm-dev qnx-test-xterm
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xterm.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xterm.list
rm var/lib/manual/xterm.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xterm` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (26 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libx11 libxt libxmu libxaw libxpm libxft libxext libxrender libxinerama libice libsm fontconfig freetype ncurses xorgproto
```

<details><summary>Full build chain (26)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`libice`](../libice/) [`libpng`](../libpng/) [`libsm`](../libsm/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxaw`](../libxaw/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxinerama`](../libxinerama/) [`libxmu`](../libxmu/) [`libxpm`](../libxpm/) [`libxrender`](../libxrender/) [`libxt`](../libxt/) [`ncurses`](../ncurses/) [`pthread-stubs`](../pthread-stubs/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://invisible-island.net/archives/xterm/xterm-415.tgz
mkdir -p dist src/xterm
curl -fL -o dist/$(basename $URL) $URL
echo "e49e735169ce84f1f9e389f5e84862740f0cc98711bb81f6b9260e41990bd989  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/xterm --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/xterm < ports/xterm/patches/0001-qnxnto-no-unix-h.patch
```

**[`0001-qnxnto-no-unix-h.patch`](patches/0001-qnxnto-no-unix-h.patch)** — Include <unix.h> in resize.c only on QNX 4, not on QNX Neutrino.

> resize.c includes <unix.h> for every __QNX__ target, a header of QNX 4
> (Watcom) days. On QNX Neutrino (QNX 6 and later, __QNXNTO__) nothing in
> resize.c needs it, and on QNX 8 it is harmful: <unix.h> pulls in the SDP's
> <termcap.h>, whose tgetent()/tgetstr()/tgoto()/tputs() prototypes (char *
> arguments) conflict with the const ones of ncurses' <termcap.h>, which
> resize.c already has through xtermcap.h -- the build stops with
> "conflicting types for 'tgetent'". Keep the include for QNX 4 only, as
> main.c and xterm_io.h already distinguish __QNX__ from __QNXNTO__.

Touches: `resize.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/xterm; B=build/$QNX_ARCH/xterm; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/share/applications"
  install -m 0644 "$S/xterm.desktop" "$S/uxterm.desktop" "$STAGE$PREFIX/share/applications/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xterm: the X terminal emulator (VT102/VT220/VT420 and xterm control sequences, 256 and direct colour, Unicode, sixel graphics, Tektronix 4014).
- Release tarball, signed by its author (xterm-415.tgz.asc, key 1988 2D92 DDA4 C400 C22C 0D56 CC2A F447 2167 BE03, Thomas E. Dickey; good signature).
- libxaw: xterm's menus and scrollbar are Athena widgets (configure stops without them). libxft/fontconfig/freetype: anti-aliased TrueType fonts (-fa); libxpm: the colour icon; libxinerama: maximizing to one monitor; ncurses: the terminal database. The terminfo entries xterm sets $TERM to (xterm, xterm-256color) come with ncurses.
- --disable-setuid/--disable-setgid, --without-utempter: an ordinary 0755 program. xterm needs privileges only to write utmp/lastlog login records, and QNX 8 has no utmpx (configure: "utmp implementation... no"). It opens its pseudo-terminal with upstream's QNX Neutrino code path: the first free /dev/ptyXX master of devc-pty and its /dev/ttyXX slave. --with-app-defaults: where libXt looks for resource files (ports/libxt, $PREFIX/share/X11/app-defaults); XTerm and UXTerm's menus and fonts come from there. Icons to $PREFIX/share/pixmaps (configure would otherwise look at the build machine). --disable-luit: no luit program here; for non-UTF-8 locales xterm uses its own 8-bit handling. UTF-8 (uxterm, or a UTF-8 locale) needs no filter.
- --disable-narrowproto: configure picks narrow X prototypes from the *build* machine's config.guess (linux-gnu: yes). The X libraries here are compiled on and for QNX, where <X11/Xfuncproto.h> sets NARROWPROTO only for Linux/BSD, so they use wide prototypes (float passed as double, ...). xterm must match, or XawScrollbarSetThumb() gets garbage and the scrollbar does not work -- the failure upstream's configure comment warns about. The terminal library: configure's run test for a "full" tgetent() (one that returns the termcap text) cannot run in a cross build, and its list starts with termcap -- the SDP's own libtermcap would be taken. ncurses' tgetent() is terminfo-based, which configure records as USE_TERMINFO, as it does on a native Linux build against ncurses.
- make install: xterm, resize, uxterm and koi8rxterm, man pages, app-defaults, icons. The desktop entries upstream installs only through desktop-file-install, into the prefix of the build machine's copy of that tool; install them directly.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xterm`.

### 5. What it installs

28 files under `/usr/local`, 4 programs.

```
/usr/local/bin/koi8rxterm
/usr/local/bin/resize
/usr/local/bin/uxterm
/usr/local/bin/xterm
```

The complete list is `stage/<arch>/.manifest/xterm` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xterm
ls dists/8.0/*/ | grep '^xterm-'
```

This writes `xterm-<ver>-r0.tar.gz` (run time) and `xterm-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xterm
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xterm-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xterm-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xterm`](../../tests/src/) links xterm the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xterm`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xterm
/usr/local/bin/qnx-port-tests/test_xterm
```

```
== xterm ==
  ok   ...
PASS xterm
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xterm` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xterm`](../../tests/src/) -- a program linked against xterm the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - write the shell script
   - xterm started
   - TERM=xterm in the shell
   - WINDOWID is the top-level window
   - resize reads 80x24 back from the terminal
   - OSC 2 title change reaches WM_NAME
   - xterm -version: XTerm(414+)
   - xterm -help prints the usage
   - temp dir
   - headless X server (labwc + Xwayland) up

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xterm 414-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/xterm-414-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xterm 415-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/xterm-415-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xterm 414-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/xterm-414-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xterm 415-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/xterm-415-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **415**. Kept from earlier: `414` ([recipe and patches](versions/414/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xterm=<version>`), sources in `ported/xterm/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xterm`; port one with `scripts/port-update xterm`.

<details><summary>recipe.sh</summary>

```bash
# xterm: the X terminal emulator (VT102/VT220/VT420 and xterm control sequences,
# 256 and direct colour, Unicode, sixel graphics, Tektronix 4014).
VERSION=415
# Release tarball, signed by its author (xterm-415.tgz.asc, key 1988 2D92 DDA4
# C400 C22C 0D56 CC2A F447 2167 BE03, Thomas E. Dickey; good signature).
TARBALL=https://invisible-island.net/archives/xterm/xterm-415.tgz
SHA256=e49e735169ce84f1f9e389f5e84862740f0cc98711bb81f6b9260e41990bd989
# libxaw: xterm's menus and scrollbar are Athena widgets (configure stops without them).
# libxft/fontconfig/freetype: anti-aliased TrueType fonts (-fa); libxpm: the colour icon;
# libxinerama: maximizing to one monitor; ncurses: the terminal database. The
# terminfo entries xterm sets $TERM to (xterm, xterm-256color) come with ncurses.
DEPS="libx11 libxt libxmu libxaw libxpm libxft libxext libxrender libxinerama libice libsm fontconfig freetype ncurses xorgproto"
BUILDSYS=autotools
# --disable-setuid/--disable-setgid, --without-utempter: an ordinary 0755
# program. xterm needs privileges only to write utmp/lastlog login records,
# and QNX 8 has no utmpx (configure: "utmp implementation... no"). It opens
# its pseudo-terminal with upstream's QNX Neutrino code path: the first free
# /dev/ptyXX master of devc-pty and its /dev/ttyXX slave.
# --with-app-defaults: where libXt looks for resource files (ports/libxt,
# $PREFIX/share/X11/app-defaults); XTerm and UXTerm's menus and fonts come from there.
# Icons to $PREFIX/share/pixmaps (configure would otherwise look at the build machine).
# --disable-luit: no luit program here; for non-UTF-8 locales xterm uses its
# own 8-bit handling. UTF-8 (uxterm, or a UTF-8 locale) needs no filter.
CONF_ARGS_EXTRA=( --disable-setuid --disable-setgid --without-utempter
                  --with-app-defaults="$PREFIX/share/X11/app-defaults"
                  --with-icondir="$PREFIX/share/icons" --with-pixmapdir="$PREFIX/share/pixmaps"
                  --disable-luit --disable-narrowproto )
# --disable-narrowproto: configure picks narrow X prototypes from the *build*
# machine's config.guess (linux-gnu: yes). The X libraries here are compiled on
# and for QNX, where <X11/Xfuncproto.h> sets NARROWPROTO only for Linux/BSD, so
# they use wide prototypes (float passed as double, ...). xterm must match, or
# XawScrollbarSetThumb() gets garbage and the scrollbar does not work -- the
# failure upstream's configure comment warns about.
# The terminal library: configure's run test for a "full" tgetent() (one that
# returns the termcap text) cannot run in a cross build, and its list starts
# with termcap -- the SDP's own libtermcap would be taken. ncurses' tgetent()
# is terminfo-based, which configure records as USE_TERMINFO, as it does on a
# native Linux build against ncurses.
CONF_ENV=( cf_cv_lib_tgetent=no cf_cv_lib_part_tgetent=-lncursesw )
# make install: xterm, resize, uxterm and koi8rxterm, man pages, app-defaults,
# icons. The desktop entries upstream installs only through desktop-file-install,
# into the prefix of the build machine's copy of that tool; install them directly.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/share/applications"
  install -m 0644 "$S/xterm.desktop" "$S/uxterm.desktop" "$STAGE$PREFIX/share/applications/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
