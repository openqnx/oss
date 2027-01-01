# zenity 4.2.2

> Dialog boxes for shell scripts (GTK 4): messages, entries, lists, forms, progress

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://download.gnome.org/sources/zenity/4.2/zenity-4.2.2.tar.xz |
| SHA-256 | `019186a996096ef4fc356e21577b5673f5baa3a29ac8e3d608b753371c18018d` |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gtk4`](../gtk4/) [`libadwaita`](../libadwaita/) |
| Run-time dependencies | [`gettext`](../gettext/) [`glib`](../glib/) [`gtk4`](../gtk4/) [`libadwaita`](../libadwaita/) [`pango`](../pango/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_zenity`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `zenity`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`zenity`](https://openqnx.github.io/oss/package/x86_64/zenity.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/zenity.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add zenity` (dependencies come along); one version: `apk add zenity=<version>` | `apk del zenity` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install zenity` (dependencies first) | `oss-get remove zenity` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-zenity && /usr/local/bin/qnx-port-tests/test_zenity    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del zenity qnx-test-zenity
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/zenity.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/zenity.list
rm var/lib/manual/zenity.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild zenity` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (62 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gtk4 libadwaita
```

<details><summary>Full build chain (62)</summary>

[`appstream`](../appstream/) [`bash-completion`](../bash-completion/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`cairo`](../cairo/) [`curl`](../curl/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphene`](../graphene/) [`graphite2`](../graphite2/) [`gtk4`](../gtk4/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libadwaita`](../libadwaita/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libfyaml`](../libfyaml/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxmlb`](../libxmlb/) [`libxrender`](../libxrender/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://download.gnome.org/sources/zenity/4.2/zenity-4.2.2.tar.xz
mkdir -p dist src/zenity
curl -fL -o dist/$(basename $URL) $URL
echo "019186a996096ef4fc356e21577b5673f5baa3a29ac8e3d608b753371c18018d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/zenity --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/zenity src/zenity \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dwebkitgtk=false \
      -Dmanpage=false
ninja -C build/$QNX_ARCH/zenity
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/zenity install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- zenity: dialog boxes for shell scripts (GTK 4, libadwaita) -- messages, questions, text entry and passwords, lists, forms, calendars, scales, progress bars fed from standard input, file and colour choosers. A script reads the answer from zenity's output and exit status (0 OK, 1 Cancel, 5 timeout). Release series 4.2 (GNOME 48/49), the latest stable one.
- libadwaita >= 1.2 (AdwApplication, the message dialogs); the libadwaita component is 1.6 on GTK 4.16.
- A font for the dialog text; the dialogs' themed icons.
- - webkitgtk=false: --text-info --html needs WebKitGTK 6, which is not ported (plain-text --text-info works); - manpage=false: the man page is made by running the zenity just built through help2man, which a cross build cannot do (upstream skips it when cross building anyway; this only says so). --help is built in as usual.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH zenity`.

### 5. What it installs

923 files under `/usr/local`, 1 programs.

```
/usr/local/bin/zenity
```

The complete list is `stage/<arch>/.manifest/zenity` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa zenity
ls dists/8.0/*/ | grep '^zenity-'
```

This writes `zenity-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add zenity
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/zenity-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/zenity-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_zenity`](../../tests/src/) links zenity the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-zenity`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-zenity
/usr/local/bin/qnx-port-tests/test_zenity
```

```
== zenity ==
  ok   ...
PASS zenity
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_zenity` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_zenity`](../../tests/src/) -- a program linked against zenity the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … installed
   - desktop entry
   - labwc up (headless)
   - private D-Bus session bus
   - --version: …
   - --help lists the dialogs (--entry, --progress, ...)
   - --help-entry names --entry-text
   - --entry --timeout: printed 'qnx-port', exit 5
   - --calendar --date-format=%Y-…-…: 2026-12-24, exit 5
   - --scale --value=42: 42, exit 5
   - --forms with two empty entries: ';' (the separator), exit 5
   - --question --timeout=1: exit 5
   - ZENITY_TIMEOUT=7: --info timed out with exit 7
   - --list with two columns and two rows: exit 5 at the timeout
   - --text-info --filename: exit 5
   - --progress --auto-close: closed itself at 100 (exit 0)
   - an unknown option is refused (rc …): …
   - labwc still running after the dialogs

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zenity 4.2.2-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/zenity-4.2.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zenity 4.2.2-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/zenity-4.2.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zenity 4.2.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/zenity-4.2.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zenity 4.2.2-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/zenity-4.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zenity 4.2.2-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/zenity-4.2.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | zenity 4.2.2-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/zenity-4.2.2-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.2.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add zenity=<version>`), sources in `ported/zenity/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates zenity`; port one with `scripts/port-update zenity`.

<details><summary>recipe.sh</summary>

```bash
# zenity: dialog boxes for shell scripts (GTK 4, libadwaita) -- messages,
# questions, text entry and passwords, lists, forms, calendars, scales,
# progress bars fed from standard input, file and colour choosers. A script
# reads the answer from zenity's output and exit status (0 OK, 1 Cancel,
# 5 timeout). Release series 4.2 (GNOME 48/49), the latest stable one.
VERSION=4.2.2
TARBALL=https://download.gnome.org/sources/zenity/4.2/zenity-4.2.2.tar.xz
SHA256=019186a996096ef4fc356e21577b5673f5baa3a29ac8e3d608b753371c18018d
# libadwaita >= 1.2 (AdwApplication, the message dialogs); the libadwaita
# component is 1.6 on GTK 4.16.
DEPS="glib gtk4 libadwaita"
# A font for the dialog text; the dialogs' themed icons.
RUNTIME_DEPS="gtk4 libadwaita font-dejavu"
BUILDSYS=meson
# - webkitgtk=false: --text-info --html needs WebKitGTK 6, which is not ported
#   (plain-text --text-info works);
# - manpage=false: the man page is made by running the zenity just built
#   through help2man, which a cross build cannot do (upstream skips it when
#   cross building anyway; this only says so). --help is built in as usual.
MESON_ARGS_EXTRA=( -Dwebkitgtk=false -Dmanpage=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
