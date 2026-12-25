# fuzzel 1.15.1

> Application launcher and dmenu replacement for wlroots Wayland compositors

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://codeberg.org/dnkl/fuzzel.git (tag `1.15.1`) |
| Build system | Meson |
| QNX patches | 3 |
| Build dependencies | [`pixman`](../pixman/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`libxkbcommon`](../libxkbcommon/) [`fontconfig`](../fontconfig/) [`tllist`](../tllist/) [`fcft`](../fcft/) [`libpng`](../libpng/) [`linux-headers-input-codes`](../linux-headers-input-codes/) |
| Run-time dependencies | [`fcft`](../fcft/) [`fontconfig`](../fontconfig/) [`libpng`](../libpng/) [`libxkbcommon`](../libxkbcommon/) [`pixman`](../pixman/) [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fuzzel`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fuzzel` (programs, shared libraries, run-time data) and `fuzzel-dev` (headers, pkg-config/CMake files, static libraries; needs `fuzzel`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fuzzel`](https://openqnx.github.io/oss/package/x86_64/fuzzel.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fuzzel.html)) · [`fuzzel-dev`](https://openqnx.github.io/oss/package/x86_64/fuzzel-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fuzzel-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fuzzel` (dependencies come along); one version: `apk add fuzzel=<version>` | `apk del fuzzel` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fuzzel` (dependencies first) | `oss-get remove fuzzel` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fuzzel-dev` the same way, by its own name (`apk add fuzzel-dev`, `oss-get install fuzzel-dev`, by hand with its own file and list `fuzzel-dev.list`); remove it before `fuzzel`, which it needs.

```sh
# on the QNX target, as root
apk add fuzzel fuzzel-dev
apk add qnx-test-fuzzel && /usr/local/bin/qnx-port-tests/test_fuzzel    # its on-target test, from tests-8.0.6-<arch>
apk del fuzzel fuzzel-dev qnx-test-fuzzel
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fuzzel.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fuzzel.list
rm var/lib/manual/fuzzel.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fuzzel` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (33 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild pixman wayland wayland-protocols libxkbcommon fontconfig tllist fcft libpng linux-headers-input-codes
```

<details><summary>Full build chain (33)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`fcft`](../fcft/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`linux-headers-input-codes`](../linux-headers-input-codes/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`tllist`](../tllist/) [`utf8proc`](../utf8proc/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.15.1 --recurse-submodules --shallow-submodules \
    https://codeberg.org/dnkl/fuzzel.git src/fuzzel
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fuzzel < ports/fuzzel/patches/0001-qnx-stdlib-min-max.patch
patch -p1 -d src/fuzzel < ports/fuzzel/patches/0002-man-pages-need-scdoc.patch
patch -p1 -d src/fuzzel < ports/fuzzel/patches/0003-qnx-applications-dir-o-directory.patch
```

**[`0001-qnx-stdlib-min-max.patch`](patches/0001-qnx-stdlib-min-max.patch)** — #undef QNX's <stdlib.h> min()/max() before fuzzel's own

> QNX's <stdlib.h> defines min() and max() macros (for C, under the default
> _QNX_SOURCE extensions, unless they are defined already). main.c, match.c,
> render.c and wayland.c include <stdlib.h> first and then define their own;
> the bodies differ in spelling, so the compiler reports a redefinition, which
> is an error under the project's werror=true. #undef them first; the
> definitions compute the same value.

Touches: `main.c`, `match.c`, `render.c`, `wayland.c` · Upstream status: QNX-specific

**[`0002-man-pages-need-scdoc.patch`](patches/0002-man-pages-need-scdoc.patch)** — doc: build the manual pages only when scdoc is on the build machine

> doc/meson.build requires scdoc (a native dependency) unconditionally and
> there is no option to leave the manual pages out, so the configuration fails
> on a build machine without scdoc. Make the dependency optional: with scdoc
> the pages are built and installed as before, without it they are skipped with
> a warning. The program, its --help text, the example fuzzel.ini and the shell
> completions do not depend on it.

Touches: `doc/meson.build` · Upstream status: Inappropriate [build environment]

**[`0003-qnx-applications-dir-o-directory.patch`](patches/0003-qnx-applications-dir-o-directory.patch)** — xdg: open the applications directories with O_DIRECTORY

> fuzzel opens each XDG "applications" directory (and every directory below
> it) with O_RDONLY only, then reads it with fdopendir() and opens the
> .desktop files in it with openat(). On QNX openat() relative to a directory
> descriptor that was not opened with O_DIRECTORY fails with ENOTDIR, so no
> .desktop file could be opened and the launcher would list no applications.
> Open them with O_DIRECTORY, as icon.c and xdg_data_dirs() in the same file
> already do; elsewhere it only makes the intent explicit.

Touches: `xdg.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/fuzzel src/fuzzel \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dpng-backend=libpng \
      -Dsvg-backend=nanosvg \
      -Dsystem-nanosvg=disabled \
      -Denable-cairo=disabled
ninja -C build/$QNX_ARCH/fuzzel
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/fuzzel install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fuzzel: an application launcher and dmenu replacement for wlroots compositors (labwc, sway): lists the installed .desktop applications with their icons, filters them as you type (fuzzy or exact matching) and starts the selected one; with --dmenu it reads the entries from stdin and prints the choice. Fonts through fcft, drawing with pixman. Needs wlr-layer-shell.
- Keyboard layouts are compiled at start from xkeyboard-config's data.
- - PNG icons with libpng, SVG icons with the bundled nanosvg (upstream's defaults, named so that the build never depends on what is staged); - enable-cairo=disabled: cairo is only needed by the librsvg icon backend; left on "auto" the build would link cairo whenever it happens to be staged; - the manual pages need scdoc on the build machine (patches/0002: without it they are left out; --help, fuzzel.ini and the completions are installed either way).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fuzzel`.

### 5. What it installs

7 files under `/usr/local`, 1 programs.

```
/usr/local/bin/fuzzel
```

The complete list is `stage/<arch>/.manifest/fuzzel` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fuzzel
ls dists/8.0/*/ | grep '^fuzzel-'
```

This writes `fuzzel-<ver>-r0.tar.gz` (run time) and `fuzzel-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fuzzel
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fuzzel-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fuzzel-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fuzzel`](../../tests/src/) links fuzzel the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fuzzel`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fuzzel
/usr/local/bin/qnx-port-tests/test_fuzzel
```

```
== fuzzel ==
  ok   ...
PASS fuzzel
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fuzzel` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fuzzel`](../../tests/src/) -- a program linked against fuzzel the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - fuzzel --version: 1.15.1
   - built with PNG (libpng) and SVG (nanosvg) icons, without cairo
   - --help: usage with --dmenu, --config and --check-config ($(echo
   - every library fuzzel needs loads (ldd: … libraries)
   - --check-config accepts a valid fuzzel.ini
   - --check-config rejects an unknown key (names it)
   - without a compositor: exit …
   - labwc up (headless)
   - dmenu mode, --auto-select: the single entry is printed, exit 0
   - dmenu mode: fuzzel stays up on the headless compositor until stopped (no seat to select with)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fuzzel 1.15.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/fuzzel-1.15.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fuzzel 1.15.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/fuzzel-1.15.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fuzzel 1.15.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/fuzzel-1.15.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fuzzel 1.15.1-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/fuzzel-1.15.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.15.1**. Kept from earlier: `1.15.0` ([recipe and patches](versions/1.15.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fuzzel=<version>`), sources in `ported/fuzzel/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fuzzel`; port one with `scripts/port-update fuzzel`.

<details><summary>recipe.sh</summary>

```bash
# fuzzel: an application launcher and dmenu replacement for wlroots
# compositors (labwc, sway): lists the installed .desktop applications with
# their icons, filters them as you type (fuzzy or exact matching) and starts
# the selected one; with --dmenu it reads the entries from stdin and prints
# the choice. Fonts through fcft, drawing with pixman. Needs wlr-layer-shell.
VERSION=1.15.1; GIT=https://codeberg.org/dnkl/fuzzel.git; REF=1.15.1
DEPS="pixman wayland wayland-protocols libxkbcommon fontconfig tllist fcft libpng linux-headers-input-codes"
# Keyboard layouts are compiled at start from xkeyboard-config's data.
RUNTIME_DEPS="xkeyboard-config"
BUILDSYS=meson
# - PNG icons with libpng, SVG icons with the bundled nanosvg (upstream's
#   defaults, named so that the build never depends on what is staged);
# - enable-cairo=disabled: cairo is only needed by the librsvg icon backend;
#   left on "auto" the build would link cairo whenever it happens to be staged;
# - the manual pages need scdoc on the build machine (patches/0002: without it
#   they are left out; --help, fuzzel.ini and the completions are installed
#   either way).
MESON_ARGS_EXTRA=( -Dpng-backend=libpng -Dsvg-backend=nanosvg -Dsystem-nanosvg=disabled
                   -Denable-cairo=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
