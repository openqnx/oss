# gtkada 26.0.0

> Ada binding of GTK 3

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/AdaCore/gtkada.git (tag `v26.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`gtk3`](../gtk3/) [`gettext`](../gettext/) |
| Run-time dependencies | [`at-spi2-core`](../at-spi2-core/) [`cairo`](../cairo/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gnat-runtime`](../gnat-runtime/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`pango`](../pango/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gtkada`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gtkada` (programs, shared libraries, run-time data) and `gtkada-dev` (headers, pkg-config/CMake files, static libraries; needs `gtkada`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gtkada`](https://openqnx.github.io/oss/package/x86_64/gtkada.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gtkada.html)) · [`gtkada-dev`](https://openqnx.github.io/oss/package/x86_64/gtkada-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gtkada-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gtkada` (dependencies come along); one version: `apk add gtkada=<version>` | `apk del gtkada` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gtkada` (dependencies first) | `oss-get remove gtkada` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gtkada-dev` the same way, by its own name (`apk add gtkada-dev`, `oss-get install gtkada-dev`, by hand with its own file and list `gtkada-dev.list`); remove it before `gtkada`, which it needs.

```sh
# on the QNX target, as root
apk add gtkada gtkada-dev
apk add qnx-test-gtkada && /usr/local/bin/qnx-port-tests/test_gtkada    # its on-target test, from tests-8.0.6-<arch>-g
apk del gtkada gtkada-dev qnx-test-gtkada
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gtkada.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gtkada.list
rm var/lib/manual/gtkada.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gtkada` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild gnat-runtime gprbuild gtk3 gettext
```

<details><summary>Full build chain (60)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`graphite2`](../graphite2/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v26.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/AdaCore/gtkada.git src/gtkada
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gtkada; B=build/$QNX_ARCH/gtkada; mkdir -p $B
```

```bash
do_configure() {
  rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && ada_env || return 1
  local l libs=""
  for l in $("${PKG_CONFIG:-pkg-config}" --libs-only-l gtk+-3.0 gmodule-2.0); do
    case ", $libs," in *"\"$l\""*) ;; *) libs="$libs${libs:+, }\"$l\"";; esac; done
  [ -n "$libs" ] || { echo "!! pkg-config knows no gtk+-3.0"; return 1; }
  sed -e 's/@BUILD_TYPE@/Production/' -e 's/@NEED_OBJECTIVE_C@/no/' -e 's/@DEFAULT_LIBRARY_TYPE@/static/' \
      -e 's/@SO_EXT@/.so/' -e "s/@PACKAGE_VERSION@/$VERSION/" -e 's/ & (@GTK_CFLAGS_GPR@)//' \
      -e "s/@GTK_LIBS_GPR@/$libs/" -e 's/@OBJC@//' gtkada_shared.gpr.in > gtkada_shared.gpr || return 1
  ! grep -n '@' gtkada_shared.gpr || return 1
  # no guesses at include and library directories: they would be written into the installed project
  cat > gtk.gpr <<'EOG'
abstract project Gtk is
   Gtk_Default_Include := ();
   Gtk_Default_Libs    := ();
   GL_Default_Include  := ();
   GL_Default_Libs     := ();
end Gtk;
EOG
  $QNX_TRIPLE-gnatprep -DGETTEXT_INTL=True -DHAVE_GETTEXT=True src/gtkada-intl.gpb src/gtkada-intl.adb || return 1
  # static-pic and relocatable share one object directory upstream; keep them apart
  sed -i -e '/when "static-pic" | "relocatable" =>/,/when "static" =>/{
      s,"obj/gtkada/relocatable","obj/gtkada/" \& GtkAda_Shared.Library_Kind,
      s,"lib/gtkada/relocatable","lib/gtkada/" \& GtkAda_Shared.Library_Kind,}' src/gtkada.gpr
}
```

```bash
do_build() {
  ada_env && cd "$B" || return 1
  local k inc; inc=$("${PKG_CONFIG:-pkg-config}" --cflags-only-I gtk+-3.0) || return 1
  for k in $ADA_KINDS; do ada_lib_build $k src/gtkada.gpr -cargs:C $inc || return 1; done
  ada_lib_build relocatable src/tools/tools.gpr -cargs:C $inc
}
```

```bash
do_install() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do
    ada_lib_install $k src/gtkada.gpr --install-name=gtkada --build-var=GTKADA_BUILD || return 1; done
  ada_lib_install relocatable src/tools/tools.gpr --mode=usage --no-project || return 1
  rm -rf "$STAGE$PREFIX/share/gps"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gtkada" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gtkada: GtkAda, the Ada binding of GTK 3 (packages Gtk.*, Gdk.*, Glib.*, Pango.*, Cairo.* and the GtkAda.* extensions: canvas view, multi-document interface, file selection, ...; project "gtkada"), and the tool gtkada-dialog. License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1: programs that link it keep their own license. GTK itself is LGPL-2.1-or-later.
- Upstream's configure looks for a native GNAT and runs a GTK test program; it only fills in gtkada_shared.gpr, which is done here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gtkada`.

### 5. What it installs

3193 files under `/usr/local`: 2 shared-library entries, 1 programs, 2109 headers.

```
/usr/local/lib/libgtkada.so
/usr/local/lib/libgtkada.so.26.0.0
/usr/local/bin/gtkada-dialog
```

The complete list is `stage/<arch>/.manifest/gtkada` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gtkada
ls dists/8.0/*/ | grep '^gtkada-'
```

This writes `gtkada-<ver>-r0.tar.gz` (run time) and `gtkada-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gtkada
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gtkada-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gtkada-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gtkada`](../../tests/src/) links gtkada the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gtkada`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gtkada
/usr/local/bin/qnx-port-tests/test_gtkada
```

```
== gtkada ==
  ok   ...
PASS gtkada
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gtkada` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gtkada`](../../tests/src/) -- a program linked against gtkada the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: … checks

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gtkada 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gtkada-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gtkada 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gtkada-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gtkada 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gtkada-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gtkada 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gtkada-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gtkada 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gtkada-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gtkada 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gtkada-26.0.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gtkada=<version>`), sources in `ported/gtkada/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gtkada`; port one with `scripts/port-update gtkada`.

<details><summary>recipe.sh</summary>

```bash
# gtkada: GtkAda, the Ada binding of GTK 3 (packages Gtk.*, Gdk.*, Glib.*, Pango.*, Cairo.* and
# the GtkAda.* extensions: canvas view, multi-document interface, file selection, ...; project
# "gtkada"), and the tool gtkada-dialog.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1: programs that link it
# keep their own license. GTK itself is LGPL-2.1-or-later.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gtkada.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild gtk3 gettext"
. "$WS/ports/gprbuild/files/ada-env.sh"

# Upstream's configure looks for a native GNAT and runs a GTK test program; it only fills in
# gtkada_shared.gpr, which is done here.
do_configure() {
  rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && ada_env || return 1
  local l libs=""
  for l in $("${PKG_CONFIG:-pkg-config}" --libs-only-l gtk+-3.0 gmodule-2.0); do
    case ", $libs," in *"\"$l\""*) ;; *) libs="$libs${libs:+, }\"$l\"";; esac; done
  [ -n "$libs" ] || { echo "!! pkg-config knows no gtk+-3.0"; return 1; }
  sed -e 's/@BUILD_TYPE@/Production/' -e 's/@NEED_OBJECTIVE_C@/no/' -e 's/@DEFAULT_LIBRARY_TYPE@/static/' \
      -e 's/@SO_EXT@/.so/' -e "s/@PACKAGE_VERSION@/$VERSION/" -e 's/ & (@GTK_CFLAGS_GPR@)//' \
      -e "s/@GTK_LIBS_GPR@/$libs/" -e 's/@OBJC@//' gtkada_shared.gpr.in > gtkada_shared.gpr || return 1
  ! grep -n '@' gtkada_shared.gpr || return 1
  # no guesses at include and library directories: they would be written into the installed project
  cat > gtk.gpr <<'EOG'
abstract project Gtk is
   Gtk_Default_Include := ();
   Gtk_Default_Libs    := ();
   GL_Default_Include  := ();
   GL_Default_Libs     := ();
end Gtk;
EOG
  $QNX_TRIPLE-gnatprep -DGETTEXT_INTL=True -DHAVE_GETTEXT=True src/gtkada-intl.gpb src/gtkada-intl.adb || return 1
  # static-pic and relocatable share one object directory upstream; keep them apart
  sed -i -e '/when "static-pic" | "relocatable" =>/,/when "static" =>/{
      s,"obj/gtkada/relocatable","obj/gtkada/" \& GtkAda_Shared.Library_Kind,
      s,"lib/gtkada/relocatable","lib/gtkada/" \& GtkAda_Shared.Library_Kind,}' src/gtkada.gpr
}
do_build() {
  ada_env && cd "$B" || return 1
  local k inc; inc=$("${PKG_CONFIG:-pkg-config}" --cflags-only-I gtk+-3.0) || return 1
  for k in $ADA_KINDS; do ada_lib_build $k src/gtkada.gpr -cargs:C $inc || return 1; done
  ada_lib_build relocatable src/tools/tools.gpr -cargs:C $inc
}
do_install() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do
    ada_lib_install $k src/gtkada.gpr --install-name=gtkada --build-var=GTKADA_BUILD || return 1; done
  ada_lib_install relocatable src/tools/tools.gpr --mode=usage --no-project || return 1
  rm -rf "$STAGE$PREFIX/share/gps"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gtkada" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
