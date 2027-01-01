# gnome-themes-extra 3.28

> GTK 3 theme names Adwaita, Adwaita-dark, HighContrast and the HighContrast icon theme

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://download.gnome.org/sources/gnome-themes-extra/3.28/gnome-themes-extra-3.28.tar.xz |
| SHA-256 | `7c4ba0bff001f06d8983cfc105adaac42df1d1267a2591798a780bac557a5819` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gnome_themes_extra`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `gnome-themes-extra`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gnome-themes-extra`](https://openqnx.github.io/oss/package/x86_64/gnome-themes-extra.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnome-themes-extra.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gnome-themes-extra` (dependencies come along); one version: `apk add gnome-themes-extra=<version>` | `apk del gnome-themes-extra` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gnome-themes-extra` (dependencies first) | `oss-get remove gnome-themes-extra` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-gnome-themes-extra && /usr/local/bin/qnx-port-tests/test_gnome_themes_extra    # its on-target test, from tests-8.0.6-<arch>-g
apk del gnome-themes-extra qnx-test-gnome-themes-extra
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gnome-themes-extra.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gnome-themes-extra.list
rm var/lib/manual/gnome-themes-extra.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gnome-themes-extra` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
URL=https://download.gnome.org/sources/gnome-themes-extra/3.28/gnome-themes-extra-3.28.tar.xz
mkdir -p dist src/gnome-themes-extra
curl -fL -o dist/$(basename $URL) $URL
echo "7c4ba0bff001f06d8983cfc105adaac42df1d1267a2591798a780bac557a5819  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gnome-themes-extra --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gnome-themes-extra; B=build/$QNX_ARCH/gnome-themes-extra; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  local t s d="$STAGE$PREFIX/share"
  for t in Adwaita Adwaita-dark HighContrast; do
    install -d "$d/themes/$t/gtk-3.0" || return 1
    install -m 644 "$S/themes/$t/index.theme" "$d/themes/$t/" || return 1
    install -m 644 "$S/themes/$t/gtk-3.0/gtk.css" "$d/themes/$t/gtk-3.0/" || return 1
  done
  # The icon sizes of upstream's render_sizes; index.theme lists exactly these.
  install -d "$d/icons/HighContrast" || return 1
  install -m 644 "$S/themes/HighContrast/icons/index.theme" "$d/icons/HighContrast/" || return 1
  for s in 16x16 22x22 24x24 32x32 48x48 256x256 scalable; do
    [ -d "$S/themes/HighContrast/icons/$s" ] || continue
    ( cd "$S/themes/HighContrast/icons" && find "$s" \( -name '*.png' -o -name '*.svg' \) -print0 | tar cf - --null -T - ) | tar xf - -C "$d/icons/HighContrast" || return 1
  done
  [ -f "$d/icons/HighContrast/48x48/apps/accessories-calculator.png" ] || { echo "HighContrast icons not installed"; return 1; }
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gnome-themes-extra: the GTK 3 theme names Adwaita, Adwaita-dark and HighContrast as directories under share/themes (each a gtk.css that imports or defers to the theme built into GTK 3, and an index.theme), so that settings programs list them and gtk-theme-name can select them, and the HighContrast icon theme. Data only.
- The HighContrast icon theme inherits from Adwaita.
- The release archive ships every installed file ready-made (the translated index.theme files and the rendered icons). Upstream's configure exists for the two things left out here -- the GTK 2 theme engine (there is no GTK 2) and a program that re-renders the icons -- and demands intltool and gtk-update-icon-cache on the build machine for them, so the files are installed directly, to the places upstream's Makefiles put them.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gnome-themes-extra`.

### 5. What it installs

3463 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/gnome-themes-extra` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gnome-themes-extra
ls dists/8.0/*/ | grep '^gnome-themes-extra-'
```

This writes `gnome-themes-extra-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gnome-themes-extra
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gnome-themes-extra-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gnome-themes-extra-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gnome_themes_extra`](../../tests/src/) links gnome-themes-extra the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gnome-themes-extra`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gnome-themes-extra
/usr/local/bin/qnx-port-tests/test_gnome_themes_extra
```

```
== gnome-themes-extra ==
  ok   ...
PASS gnome-themes-extra
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gnome_themes_extra` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gnome_themes_extra`](../../tests/src/) -- a program linked against gnome-themes-extra the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - themes/…/index.theme: GtkTheme=…
   - themes/…/gtk-3.0/gtk.css present
   - Adwaita-dark imports GTK 3's built-in dark variant
   - HighContrast defers to the theme built into GTK 3
   - index.theme carries translated names
   - icons/HighContrast/index.theme present
   - Inherits=…
   - index.theme lists … directories
   - every listed directory exists
   - every listed directory has its [section]
   - every listed directory holds icons
   - one Size= per directory (…)
   - icon … is a PNG file
   - gtk-update-icon-cache builds a cache from the theme
   - the icon cache validates

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnome-themes-extra 3.28-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnome-themes-extra-3.28-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnome-themes-extra 3.28-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gnome-themes-extra-3.28-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnome-themes-extra 3.28-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnome-themes-extra-3.28-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnome-themes-extra 3.28-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gnome-themes-extra-3.28-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.28**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gnome-themes-extra=<version>`), sources in `ported/gnome-themes-extra/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gnome-themes-extra`; port one with `scripts/port-update gnome-themes-extra`.

<details><summary>recipe.sh</summary>

```bash
# gnome-themes-extra: the GTK 3 theme names Adwaita, Adwaita-dark and
# HighContrast as directories under share/themes (each a gtk.css that imports
# or defers to the theme built into GTK 3, and an index.theme), so that settings programs
# list them and gtk-theme-name can select them, and the HighContrast icon
# theme. Data only.
VERSION=3.28
TARBALL=https://download.gnome.org/sources/gnome-themes-extra/3.28/gnome-themes-extra-3.28.tar.xz
SHA256=7c4ba0bff001f06d8983cfc105adaac42df1d1267a2591798a780bac557a5819
# The HighContrast icon theme inherits from Adwaita.
RUNTIME_DEPS="adwaita-icon-theme"
# The release archive ships every installed file ready-made (the translated
# index.theme files and the rendered icons). Upstream's configure exists for
# the two things left out here -- the GTK 2 theme engine (there is no GTK 2)
# and a program that re-renders the icons -- and demands intltool and
# gtk-update-icon-cache on the build machine for them, so the files are
# installed directly, to the places upstream's Makefiles put them.
BUILDSYS=custom
do_build() { :; }
do_install() {
  local t s d="$STAGE$PREFIX/share"
  for t in Adwaita Adwaita-dark HighContrast; do
    install -d "$d/themes/$t/gtk-3.0" || return 1
    install -m 644 "$S/themes/$t/index.theme" "$d/themes/$t/" || return 1
    install -m 644 "$S/themes/$t/gtk-3.0/gtk.css" "$d/themes/$t/gtk-3.0/" || return 1
  done
  # The icon sizes of upstream's render_sizes; index.theme lists exactly these.
  install -d "$d/icons/HighContrast" || return 1
  install -m 644 "$S/themes/HighContrast/icons/index.theme" "$d/icons/HighContrast/" || return 1
  for s in 16x16 22x22 24x24 32x32 48x48 256x256 scalable; do
    [ -d "$S/themes/HighContrast/icons/$s" ] || continue
    ( cd "$S/themes/HighContrast/icons" && find "$s" \( -name '*.png' -o -name '*.svg' \) -print0 | tar cf - --null -T - ) | tar xf - -C "$d/icons/HighContrast" || return 1
  done
  [ -f "$d/icons/HighContrast/48x48/apps/accessories-calculator.png" ] || { echo "HighContrast icons not installed"; return 1; }
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
