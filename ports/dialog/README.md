# dialog 1.3-20260721

> Text-mode dialog boxes (menus, checklists, input boxes) for shell scripts, and libdialog

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://invisible-island.net/archives/dialog/dialog-1.3-20260721.tgz |
| SHA-256 | `62bdf59057d4f760a1cc2217827f07887b4a3eebf694c25eacd4803d2171cdc6` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`ncurses`](../ncurses/) |
| Run-time dependencies | [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_dialog`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `dialog` (programs, shared libraries, run-time data) and `dialog-dev` (headers, pkg-config/CMake files, static libraries; needs `dialog`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`dialog`](https://openqnx.github.io/oss/package/x86_64/dialog.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dialog.html)) · [`dialog-dev`](https://openqnx.github.io/oss/package/x86_64/dialog-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/dialog-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add dialog` (dependencies come along); one version: `apk add dialog=<version>` | `apk del dialog` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install dialog` (dependencies first) | `oss-get remove dialog` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`dialog-dev` the same way, by its own name (`apk add dialog-dev`, `oss-get install dialog-dev`, by hand with its own file and list `dialog-dev.list`); remove it before `dialog`, which it needs.

```sh
# on the QNX target, as root
apk add dialog dialog-dev
apk add qnx-test-dialog && /usr/local/bin/qnx-port-tests/test_dialog    # its on-target test, from tests-8.0.6-<arch>
apk del dialog dialog-dev qnx-test-dialog
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/dialog.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/dialog.list
rm var/lib/manual/dialog.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild dialog` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild ncurses
```

### 2. Get the upstream source

```bash
URL=https://invisible-island.net/archives/dialog/dialog-1.3-20260721.tgz
mkdir -p dist src/dialog
curl -fL -o dist/$(basename $URL) $URL
echo "62bdf59057d4f760a1cc2217827f07887b4a3eebf694c25eacd4803d2171cdc6  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/dialog --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/dialog < ports/dialog/patches/0001-qnx-shared-library-soname.patch
patch -p1 -d src/dialog < ports/dialog/patches/0002-qnx-utf8-labels.patch
```

**[`0001-qnx-shared-library-soname.patch`](patches/0001-qnx-shared-library-soname.patch)** — Give the QNX shared library (libdialog) an soname.

> configure builds QNX (nto-qnx*) shared libraries with the old BSD rule
> (${LD} -Bshareable): the cross ld is called directly, without the compiler
> driver's target libraries, and the library gets no DT_SONAME. A program
> linked against libdialog.so then records that file name -- the -dev symlink
> -- instead of the versioned run-time name, and fails to start where only the
> run-time library is installed. Use the soname scheme of the Linux case
> (lib<name>.so.<ABI_VERSION>), linked through the compiler driver, as the
> ncurses port does with the same macro.
>
> aclocal.m4 (CF_SHARED_OPTS) is changed with configure, so a regenerated
> configure keeps it.

Touches: `aclocal.m4`, `configure` · Upstream status: QNX-specific

**[`0002-qnx-utf8-labels.patch`](patches/0002-qnx-utf8-labels.patch)** — Lay out UTF-8 labels by display width on QNX.

> Why: on QNX 8 (SDP 8.0.6) dialog lays out every non-ASCII label by bytes.
> Two QNX libc properties cause it:
>
> 1. setlocale(LC_ALL, "") does not accept C.UTF-8 or en_US.UTF-8; the
>    locale stays "C" (or "POSIX") although nl_langinfo(CODESET) is "UTF-8"
>    and mbrtowc() decodes UTF-8. dialog's have_locale() takes a locale named
>    C/POSIX for single-byte text, so a Korean label counts as one character
>    per byte, each shown as "M-x" and four columns wide.
> 2. wcwidth() returns -1 for every code point above U+007F, in every
>    locale, so even on the multibyte path a Hangul syllable would be one
>    column (wunctrl's length) instead of two.
>
> The fix, for __QNX__ only: have_locale() is also true when the codeset is
> UTF-8 and mbrtowc() decodes a UTF-8 sequence, and dialog's wcwidth calls go to dlg_qnx_wcwidth(), which keeps
> libc's answer wherever libc has one (ASCII, or a later libc that knows
> Unicode) and otherwise gives 2 for East Asian Wide/Fullwidth ranges
> (Hangul, CJK, kana, fullwidth forms, emoji), 0 for common combining marks
> (including the medial/final Hangul jamo) and 1 for the rest. The table is
> deliberately small; it matches ncurses' own table (used on QNX by this
> tree's ncurses) for Korean, Chinese and Japanese text. Drawing the text is
> ncurses' job: the labels show correctly where libncursesw has its QNX width
> fix too.

Touches: `dlg_internals.h`, `inputstr.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/dialog; B=build/$QNX_ARCH/dialog; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install-full || return 1
  local d="$STAGE$PREFIX/lib" f so
  f=$(cd "$d" && ls libdialog.so.* | head -n 1)
  so=$("$QNX_HOST/usr/bin/$QNX_TRIPLE-readelf" -d "$d/$f" | sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p')
  [ -n "$so" ] || return 1
  [ "$so" = "$f" ] || ln -sfn "$f" "$d/$so"
  ln -sfn "$so" "$d/libdialog.so"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- dialog: text-mode dialog boxes from shell scripts (menu, checklist, radiolist, inputbox, msgbox, yesno, gauge, form, ...) in the style of the Linux kernel's menuconfig, plus libdialog and its headers for C programs. Thomas E. Dickey's dialog; the tarball is signed by the author (key 19882D92DDA4C400C22C0D56CC2AF4472167BE03, checked when it was pinned).
- --with-ncursesw --enable-widec: this tree's wide-character ncurses, so UTF-8 labels (Korean, say) are laid out by display width, not by bytes. --with-shared: libdialog.so for C programs, the repository's usual form (patches/0001 gives it an soname on QNX). --enable-pc-files: dialog.pc next to ncurses' own .pc files; the directory is the target path, make install puts DESTDIR in front. --disable-rpath-hack: configure would otherwise add -Wl,-rpath for every library directory it found outside the default search path -- here the staging tree of the build machine, which does not exist on a target. --disable-nls: dialog's own button and help texts stay English (every one of them can be set from the command line: --ok-label, --exit-label, ...); gettext would add libintl for these few strings only.
- The SDP ships an ncurses of its own (6.4, another ABI) in usr/include; this tree's headers are in include/ncursesw. Name that directory first, so the headers configure probes and the compiler sees are the ones of the library that is linked (as for ncdu).
- "make install" installs only the program and its manual page; install-full adds libdialog, its headers, dialog-config and dialog.pc -- but only the file libdialog.so.<release> (1.3): the links to it that the build makes in its own directory, the soname (libdialog.so.<ABI>, 15.0.0) and the development name libdialog.so, are not installed, so the program could not load its library and nothing could link -ldialog. Make the same two links.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH dialog`.

### 5. What it installs

12 files under `/usr/local`: 3 shared-library entries, 2 programs, 4 headers.

```
/usr/local/lib/libdialog.so
/usr/local/lib/libdialog.so.1.3
/usr/local/lib/libdialog.so.15.0.0
/usr/local/bin/dialog
/usr/local/bin/dialog-config
```

The complete list is `stage/<arch>/.manifest/dialog` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa dialog
ls dists/8.0/*/ | grep '^dialog-'
```

This writes `dialog-<ver>-r0.tar.gz` (run time) and `dialog-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add dialog
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/dialog-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/dialog-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_dialog`](../../tests/src/) links dialog the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-dialog`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-dialog
/usr/local/bin/qnx-port-tests/test_dialog
```

```
== dialog ==
  ok   ...
PASS dialog
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_dialog` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_dialog`](../../tests/src/) -- a program linked against dialog the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - dialog_version() is 1.3-20260721
   - ASCII label: 7 columns
   - bin/dialog installed
   - --menu draws title, items and the Cancel button

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dialog 1.3.20260721-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/dialog-1.3.20260721-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dialog 1.3.20260721-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/dialog-1.3.20260721-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dialog 1.3.20260721-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/dialog-1.3.20260721-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | dialog 1.3.20260721-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/dialog-1.3.20260721-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.3-20260721**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add dialog=<version>`), sources in `ported/dialog/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates dialog`; port one with `scripts/port-update dialog`.

<details><summary>recipe.sh</summary>

```bash
# dialog: text-mode dialog boxes from shell scripts (menu, checklist,
# radiolist, inputbox, msgbox, yesno, gauge, form, ...) in the style of the
# Linux kernel's menuconfig, plus libdialog and its headers for C programs.
# Thomas E. Dickey's dialog; the tarball is signed by the author (key
# 19882D92DDA4C400C22C0D56CC2AF4472167BE03, checked when it was pinned).
VERSION=1.3-20260721
TARBALL=https://invisible-island.net/archives/dialog/dialog-1.3-20260721.tgz
SHA256=62bdf59057d4f760a1cc2217827f07887b4a3eebf694c25eacd4803d2171cdc6
DEPS="ncurses"
BUILDSYS=autotools
# --with-ncursesw --enable-widec: this tree's wide-character ncurses, so
# UTF-8 labels (Korean, say) are laid out by display width, not by bytes.
# --with-shared: libdialog.so for C programs, the repository's usual form
# (patches/0001 gives it an soname on QNX).
# --enable-pc-files: dialog.pc next to ncurses' own .pc files; the directory
# is the target path, make install puts DESTDIR in front.
# --disable-rpath-hack: configure would otherwise add -Wl,-rpath for every
# library directory it found outside the default search path -- here the
# staging tree of the build machine, which does not exist on a target.
# --disable-nls: dialog's own button and help texts stay English (every one
# of them can be set from the command line: --ok-label, --exit-label, ...);
# gettext would add libintl for these few strings only.
CONF_ARGS_EXTRA=( --with-ncursesw --enable-widec --with-shared
                  --enable-pc-files --with-pkg-config-libdir="$PREFIX/lib/pkgconfig"
                  --disable-rpath-hack --disable-nls )
# The SDP ships an ncurses of its own (6.4, another ABI) in usr/include; this
# tree's headers are in include/ncursesw. Name that directory first, so the
# headers configure probes and the compiler sees are the ones of the library
# that is linked (as for ncdu).
CONF_ENV=( CPPFLAGS="-D_QNX_SOURCE -DNCURSES_WIDECHAR -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
# "make install" installs only the program and its manual page; install-full
# adds libdialog, its headers, dialog-config and dialog.pc -- but only the
# file libdialog.so.<release> (1.3): the links to it that the build makes in
# its own directory, the soname (libdialog.so.<ABI>, 15.0.0) and the
# development name libdialog.so, are not installed, so the program could not
# load its library and nothing could link -ldialog. Make the same two links.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install-full || return 1
  local d="$STAGE$PREFIX/lib" f so
  f=$(cd "$d" && ls libdialog.so.* | head -n 1)
  so=$("$QNX_HOST/usr/bin/$QNX_TRIPLE-readelf" -d "$d/$f" | sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p')
  [ -n "$so" ] || return 1
  [ "$so" = "$f" ] || ln -sfn "$f" "$d/$so"
  ln -sfn "$so" "$d/libdialog.so"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
