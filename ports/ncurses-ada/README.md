# ncurses-ada 6.6

> AdaCurses, the Ada binding of ncurses

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/ncurses/ncurses-6.6.tar.gz |
| SHA-256 | `355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`ncurses`](../ncurses/) |
| Run-time dependencies | [`gnat-runtime`](../gnat-runtime/) [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ncurses_ada`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ncurses-ada` (programs, shared libraries, run-time data) and `ncurses-ada-dev` (headers, pkg-config/CMake files, static libraries; needs `ncurses-ada`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ncurses-ada`](https://openqnx.github.io/oss/package/x86_64/ncurses-ada.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ncurses-ada.html)) · [`ncurses-ada-dev`](https://openqnx.github.io/oss/package/x86_64/ncurses-ada-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ncurses-ada-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ncurses-ada` (dependencies come along); one version: `apk add ncurses-ada=<version>` | `apk del ncurses-ada` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ncurses-ada` (dependencies first) | `oss-get remove ncurses-ada` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ncurses-ada-dev` the same way, by its own name (`apk add ncurses-ada-dev`, `oss-get install ncurses-ada-dev`, by hand with its own file and list `ncurses-ada-dev.list`); remove it before `ncurses-ada`, which it needs.

```sh
# on the QNX target, as root
apk add ncurses-ada ncurses-ada-dev
apk add qnx-test-ncurses-ada && /usr/local/bin/qnx-port-tests/test_ncurses_ada    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ncurses-ada ncurses-ada-dev qnx-test-ncurses-ada
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ncurses-ada.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ncurses-ada.list
rm var/lib/manual/ncurses-ada.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ncurses-ada` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gnat-runtime gprbuild ncurses
```

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/ncurses/ncurses-6.6.tar.gz
mkdir -p dist src/ncurses-ada
curl -fL -o dist/$(basename $URL) $URL
echo "355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ncurses-ada --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ncurses-ada; B=build/$QNX_ARCH/ncurses-ada; mkdir -p $B
```

```bash
do_configure() {
  local A="$S/Ada95" D="$B/ada_src" I="$STAGE_SYSROOT$PREFIX/include" f
  rm -rf "$B" && mkdir -p "$D" && ada_env || return 1
  cp "$A"/src/*.ad[bs] "$A"/src/*.c "$A"/src/*.h "$D" || return 1
  cp "$WS/ports/ncurses-ada/files/adacurses.gpr" "$B" || return 1
  printf '#define %s 1\n' HAVE_INTTYPES_H HAVE_STDINT_H HAVE_STDLIB_H HAVE_NCURSESW_NCURSES_H \
    USE_WIDEC_SUPPORT > "$D/ncurses_cfg.h"
  # gen.c runs on this machine with the staged ncurses headers. It prints macro values and the
  # layout of MEVENT and attr_t: fixed-width and int members, the same on both 64-bit systems.
  gcc -O1 -DHAVE_NCURSESW_NCURSES_H -D_XOPEN_SOURCE_EXTENDED -I"$I/ncursesw" "$A/gen/gen.c" -o "$B/gen" \
    && ( cd "$B" && ./gen '' ) > "$D/terminal_interface-curses_constants.ads" || return 1
  echo "define(OPT_KEY_RESIZE,\`')dnl" > "$B/options.m4"
  for f in "$A"/gen/terminal_interface-curses*.m4; do
    ( cd "$B" && m4 -DNCURSES_EXT_FUNCS=1 -DM4MACRO="$A/gen/normal.m4" "$f" ) \
      | sed '/^-- *-\*- ada -\*-.*/d' > "$D/$(basename "$f" .m4)" || return 1
  done
  $QNX_TRIPLE-gnatprep -DADA_TRACE=FALSE -DPRAGMA_UNREF=TRUE \
    "$A/src/terminal_interface-curses-trace.adb_p" "$D/terminal_interface-curses-trace.adb"
}
```

```bash
do_build() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do
    ada_lib_build $k adacurses.gpr -cargs:C "-I$STAGE_SYSROOT$PREFIX/include/ncursesw" || return 1; done
}
```

```bash
do_install() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do ada_lib_install $k adacurses.gpr --install-name=adacurses || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/ncurses-ada" "$S/COPYING"
  # the sample programs, as source
  install -Dm644 -t "$STAGE$PREFIX/share/examples/adacurses" "$S"/Ada95/samples/*.ad? "$S/Ada95/samples/explain.txt"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ncurses-ada: AdaCurses, the Ada binding that comes with ncurses (package Terminal_Interface.Curses and its Menus, Forms, Panels, Mouse, Text_IO children; project "adacurses"). Built from the Ada95 directory of the ncurses release against the installed ncurses component, which stays as it is (it is built --without-ada). License: MIT-X11 (ncurses): no condition for programs that link it. Same version as ports/ncurses: update both together.
- Ada95/configure and its makefiles look for a native gnatmake or gprbuild. What they do for the library: a C program writes the constants of <ncurses.h> as an Ada package, m4 expands the package specifications, gnatprep selects the body of the trace package.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ncurses-ada`.

### 5. What it installs

437 files under `/usr/local`: 3 shared-library entries, 234 headers.

```
/usr/local/lib/libadacurses.so
/usr/local/lib/libadacurses.so.6
/usr/local/lib/libadacurses.so.6.6
```

The complete list is `stage/<arch>/.manifest/ncurses-ada` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ncurses-ada
ls dists/8.0/*/ | grep '^ncurses-ada-'
```

This writes `ncurses-ada-<ver>-r0.tar.gz` (run time) and `ncurses-ada-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ncurses-ada
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ncurses-ada-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ncurses-ada-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ncurses_ada`](../../tests/src/) links ncurses-ada the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ncurses-ada`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ncurses-ada
/usr/local/bin/qnx-port-tests/test_ncurses_ada
```

```
== ncurses-ada ==
  ok   ...
PASS ncurses-ada
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ncurses_ada` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ncurses_ada`](../../tests/src/) -- a program linked against ncurses-ada the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: … checks

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncurses-ada 6.6-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ncurses-ada-6.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncurses-ada 6.6-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ncurses-ada-6.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncurses-ada 6.6-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ncurses-ada-6.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ncurses-ada 6.6-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ncurses-ada-6.6-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ncurses-ada=<version>`), sources in `ported/ncurses-ada/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ncurses-ada`; port one with `scripts/port-update ncurses-ada`.

<details><summary>recipe.sh</summary>

```bash
# ncurses-ada: AdaCurses, the Ada binding that comes with ncurses (package
# Terminal_Interface.Curses and its Menus, Forms, Panels, Mouse, Text_IO children; project
# "adacurses"). Built from the Ada95 directory of the ncurses release against the installed
# ncurses component, which stays as it is (it is built --without-ada).
#
# License: MIT-X11 (ncurses): no condition for programs that link it.
#
# Same version as ports/ncurses: update both together.
VERSION=6.6
TARBALL=https://ftp.gnu.org/gnu/ncurses/ncurses-6.6.tar.gz
SHA256=355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11
BUILDSYS=custom
DEPS="gnat-runtime gprbuild ncurses"
. "$WS/ports/gprbuild/files/ada-env.sh"

# Ada95/configure and its makefiles look for a native gnatmake or gprbuild. What they do for
# the library: a C program writes the constants of <ncurses.h> as an Ada package, m4 expands
# the package specifications, gnatprep selects the body of the trace package.
do_configure() {
  local A="$S/Ada95" D="$B/ada_src" I="$STAGE_SYSROOT$PREFIX/include" f
  rm -rf "$B" && mkdir -p "$D" && ada_env || return 1
  cp "$A"/src/*.ad[bs] "$A"/src/*.c "$A"/src/*.h "$D" || return 1
  cp "$WS/ports/ncurses-ada/files/adacurses.gpr" "$B" || return 1
  printf '#define %s 1\n' HAVE_INTTYPES_H HAVE_STDINT_H HAVE_STDLIB_H HAVE_NCURSESW_NCURSES_H \
    USE_WIDEC_SUPPORT > "$D/ncurses_cfg.h"
  # gen.c runs on this machine with the staged ncurses headers. It prints macro values and the
  # layout of MEVENT and attr_t: fixed-width and int members, the same on both 64-bit systems.
  gcc -O1 -DHAVE_NCURSESW_NCURSES_H -D_XOPEN_SOURCE_EXTENDED -I"$I/ncursesw" "$A/gen/gen.c" -o "$B/gen" \
    && ( cd "$B" && ./gen '' ) > "$D/terminal_interface-curses_constants.ads" || return 1
  echo "define(OPT_KEY_RESIZE,\`')dnl" > "$B/options.m4"
  for f in "$A"/gen/terminal_interface-curses*.m4; do
    ( cd "$B" && m4 -DNCURSES_EXT_FUNCS=1 -DM4MACRO="$A/gen/normal.m4" "$f" ) \
      | sed '/^-- *-\*- ada -\*-.*/d' > "$D/$(basename "$f" .m4)" || return 1
  done
  $QNX_TRIPLE-gnatprep -DADA_TRACE=FALSE -DPRAGMA_UNREF=TRUE \
    "$A/src/terminal_interface-curses-trace.adb_p" "$D/terminal_interface-curses-trace.adb"
}
do_build() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do
    ada_lib_build $k adacurses.gpr -cargs:C "-I$STAGE_SYSROOT$PREFIX/include/ncursesw" || return 1; done
}
do_install() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do ada_lib_install $k adacurses.gpr --install-name=adacurses || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/ncurses-ada" "$S/COPYING"
  # the sample programs, as source
  install -Dm644 -t "$STAGE$PREFIX/share/examples/adacurses" "$S"/Ada95/samples/*.ad? "$S/Ada95/samples/explain.txt"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
