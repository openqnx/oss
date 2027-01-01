# gspell 1.14.6

> Spell checking for GTK 3 text views and entries (Enchant, ICU)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://download.gnome.org/sources/gspell/1.14/gspell-1.14.6.tar.xz |
| SHA-256 | `d02a6f1ff3cf324798f184062a6777302ef4b325deab277d8469d3816c69282d` |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gtk3`](../gtk3/) [`enchant`](../enchant/) [`icu`](../icu/) |
| Run-time dependencies | [`enchant`](../enchant/) [`gettext`](../gettext/) [`glib`](../glib/) [`gtk3`](../gtk3/) [`icu`](../icu/) [`pango`](../pango/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gspell`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gspell` (programs, shared libraries, run-time data) and `gspell-dev` (headers, pkg-config/CMake files, static libraries; needs `gspell`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gspell`](https://openqnx.github.io/oss/package/x86_64/gspell.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gspell.html)) · [`gspell-dev`](https://openqnx.github.io/oss/package/x86_64/gspell-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gspell-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gspell` (dependencies come along); one version: `apk add gspell=<version>` | `apk del gspell` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gspell` (dependencies first) | `oss-get remove gspell` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gspell-dev` the same way, by its own name (`apk add gspell-dev`, `oss-get install gspell-dev`, by hand with its own file and list `gspell-dev.list`); remove it before `gspell`, which it needs.

```sh
# on the QNX target, as root
apk add gspell gspell-dev
apk add qnx-test-gspell && /usr/local/bin/qnx-port-tests/test_gspell    # its on-target test, from tests-8.0.6-<arch>-g
apk del gspell gspell-dev qnx-test-gspell
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gspell.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gspell.list
rm var/lib/manual/gspell.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gspell` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild glib gtk3 enchant icu
```

<details><summary>Full build chain (60)</summary>

[`aspell`](../aspell/) [`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`enchant`](../enchant/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://download.gnome.org/sources/gspell/1.14/gspell-1.14.6.tar.xz
mkdir -p dist src/gspell
curl -fL -o dist/$(basename $URL) $URL
echo "d02a6f1ff3cf324798f184062a6777302ef4b325deab277d8469d3816c69282d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gspell --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/gspell src/gspell \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dgobject_introspection=false \
      -Dvapi=false \
      -Dgtk_doc=false \
      -Dtests=false \
      -Dinstall_tests=false \
      -Dgspell_app=true
ninja -C build/$QNX_ARCH/gspell
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/gspell install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gspell: spell checking for GTK 3 applications -- a GspellChecker on top of Enchant, inline checking of a GtkTextView/GtkEntry (red underlines, the suggestions in the context menu), a "check spelling" dialog and language chooser; language names come from ICU. Mousepad's spell check plugin uses it. The words come from Enchant's providers (here aspell): with the aspell-en dictionary, English (en_US, en_GB, en_CA, en_AU) is checked.
- A dictionary: without one every language list is empty.
- - no GObject introspection data and no Vala bindings (no g-ir-scanner or vapigen that can run for the target); no gtk-doc reference; - no unit tests (they need a display at build time), so none installed; - gspell-app (a small window to try the checker) is built: it is how a user sees the dictionaries work.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gspell`.

### 5. What it installs

87 files under `/usr/local`: 2 shared-library entries, 1 programs, 14 headers.

```
/usr/local/lib/libgspell-1.so
/usr/local/lib/libgspell-1.so.3
/usr/local/bin/gspell-app1
```

The complete list is `stage/<arch>/.manifest/gspell` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gspell
ls dists/8.0/*/ | grep '^gspell-'
```

This writes `gspell-<ver>-r0.tar.gz` (run time) and `gspell-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gspell
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gspell-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gspell-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gspell`](../../tests/src/) links gspell the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gspell`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gspell
/usr/local/bin/qnx-port-tests/test_gspell
```

```
== gspell ==
  ok   ...
PASS gspell
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gspell` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gspell`](../../tests/src/) -- a program linked against gspell the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mkdtemp
   - en_US is available (Enchant -> aspell -> aspell-en)
   - en_GB is available
   - ICU language name: \"English (United States)\"
   - ICU language name: \"English (United Kingdom)\"
   - an unknown code: lookup returns NULL
   - a default language
   - gspell_checker_new(en_US)
   - \"hello\", \"receive\", \"kernel\" are correct
   - \"recieve\" is misspelt
   - en_US: \"color\" yes, \"colour\" no
   - the contraction \"don't\" is correct
   - a number is not a misspelling
   - suggestions for \"recieve\" include \"receive\"
   - suggestions for \"teh\" include \"the\"
   - \"qnxportword\" is unknown
   - after add_word_to_session it is correct
   - clear_session forgets it
   - after add_word_to_personal it is correct
   - the personal word is in Enchant's per-user list ($XDG_CONFIG_HOME/enchant)
   - the Enchant dictionary behind the checker
   - set_language(en_GB)
   - en_GB: \"colour\" yes, \"color\" no
   - en_GB: \"centre\"
   - GspellTextBuffer holds the checker
   - ... and 1 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gspell 1.14.6-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gspell-1.14.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gspell 1.14.6-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/gspell-1.14.6-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gspell 1.14.6-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gspell-1.14.6-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gspell 1.14.6-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gspell-1.14.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gspell 1.14.6-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/gspell-1.14.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gspell 1.14.6-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gspell-1.14.6-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.14.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gspell=<version>`), sources in `ported/gspell/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gspell`; port one with `scripts/port-update gspell`.

<details><summary>recipe.sh</summary>

```bash
# gspell: spell checking for GTK 3 applications -- a GspellChecker on top of
# Enchant, inline checking of a GtkTextView/GtkEntry (red underlines, the
# suggestions in the context menu), a "check spelling" dialog and language
# chooser; language names come from ICU. Mousepad's spell check plugin uses
# it. The words come from Enchant's providers (here aspell): with the aspell-en
# dictionary, English (en_US, en_GB, en_CA, en_AU) is checked.
VERSION=1.14.6
TARBALL=https://download.gnome.org/sources/gspell/1.14/gspell-1.14.6.tar.xz
SHA256=d02a6f1ff3cf324798f184062a6777302ef4b325deab277d8469d3816c69282d
DEPS="glib gtk3 enchant icu"
# A dictionary: without one every language list is empty.
RUNTIME_DEPS="enchant aspell-en"
BUILDSYS=meson
# - no GObject introspection data and no Vala bindings (no g-ir-scanner or
#   vapigen that can run for the target); no gtk-doc reference;
# - no unit tests (they need a display at build time), so none installed;
# - gspell-app (a small window to try the checker) is built: it is how a
#   user sees the dictionaries work.
MESON_ARGS_EXTRA=( -Dgobject_introspection=false -Dvapi=false -Dgtk_doc=false
                   -Dtests=false -Dinstall_tests=false -Dgspell_app=true )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
