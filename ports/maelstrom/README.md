# maelstrom 3.0.7-git-20251116

> Maelstrom, the Asteroids-like arcade game from Ambrosia Software (SDL2, network play)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/Maelstrom.git |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`sdl2`](../sdl2/) [`sdl2-net`](../sdl2-net/) |
| Run-time dependencies | [`sdl2`](../sdl2/) [`sdl2-net`](../sdl2-net/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_maelstrom`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `maelstrom` (programs, shared libraries, run-time data) and `maelstrom-dev` (headers, pkg-config/CMake files, static libraries; needs `maelstrom`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`maelstrom`](https://openqnx.github.io/oss/package/x86_64/maelstrom.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/maelstrom.html)) · [`maelstrom-dev`](https://openqnx.github.io/oss/package/x86_64/maelstrom-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/maelstrom-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add maelstrom` (dependencies come along); one version: `apk add maelstrom=<version>` | `apk del maelstrom` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install maelstrom` (dependencies first) | `oss-get remove maelstrom` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`maelstrom-dev` the same way, by its own name (`apk add maelstrom-dev`, `oss-get install maelstrom-dev`, by hand with its own file and list `maelstrom-dev.list`); remove it before `maelstrom`, which it needs.

```sh
# on the QNX target, as root
apk add maelstrom maelstrom-dev
apk add qnx-test-maelstrom && /usr/local/bin/qnx-port-tests/test_maelstrom    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del maelstrom maelstrom-dev qnx-test-maelstrom
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/maelstrom.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/maelstrom.list
rm var/lib/manual/maelstrom.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild maelstrom` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild sdl2 sdl2-net
```

<details><summary>Full build chain (3)</summary>

[`libiconv`](../libiconv/) [`sdl2`](../sdl2/) [`sdl2-net`](../sdl2-net/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/libsdl-org/Maelstrom.git src/maelstrom
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/maelstrom < ports/maelstrom/patches/0001-netd-include-sys-select-h.patch
```

**[`0001-netd-include-sys-select-h.patch`](patches/0001-netd-include-sys-select-h.patch)** — Include <sys/select.h> in the network game server.

> Maelstrom-netd waits for its players with select() and fd_set, which POSIX
> declares in <sys/select.h>. The file never includes it: on Linux
> <sys/types.h> brings it in, on QNX it does not, and the compiler stops at
> "unknown type name 'fd_set'".
>
> (github.com/qnx/codelabs, build-maelstrom-on-qnx/Maelstrom.patch).

Touches: `Maelstrom-netd.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/maelstrom; B=build/$QNX_ARCH/maelstrom; mkdir -p $B
```

```bash
do_patch() {
  ( cd "$SRCROOT" && rm -f configure aclocal.m4 config.sub config.guess && \
    aclocal && automake --foreign --add-missing --copy --force-missing && autoconf )
}
```

```bash
do_install() {
  # The documents go with the data, not into share/doc: share/doc is packaged
  # in maelstrom-dev, and COPYING.txt wants the licence and Ambrosia documents
  # to stay with the game.
  local g="$STAGE$PREFIX/games/Maelstrom" d="$STAGE$PREFIX/games/Maelstrom/Docs"
  install -Dm755 "$B/Maelstrom" "$STAGE$PREFIX/bin/Maelstrom"
  install -Dm755 "$B/Maelstrom-netd" "$STAGE$PREFIX/bin/Maelstrom-netd"
  install -d "$g/Images" "$d"
  install -m644 "$S"/Images/*.bmp "$S"/Images/*.cicn "$g/Images/"
  install -m644 "$S/Maelstrom_Fonts" "$S/Maelstrom_Sounds" "$S/Maelstrom_Sprites" "$S/icon.bmp" "$S/icon.xpm" "$g/"
  install -m644 "$S"/README*.txt "$S/CREDITS.txt" "$S/COPYING.txt" "$S/COPYING.GPL" "$S"/Docs/*.txt "$d/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Maelstrom: the Asteroids-like arcade game Ambrosia Software published for the Macintosh in 1992, in Sam Lantinga's SDL port -- the original sprites, sounds and fonts (read from the Macintosh resource files the game ships), keyboard and joystick control, and network games for up to three players (Maelstrom-netd is the meeting-point server for them). The Maelstrom 3.0 line (SDL2, SDL2_net) at the commit QNX's "Building Maelstrom on QNX" codelab builds: the head of upstream's Maelstrom3 branch, six commits after the release-3.0.7 tag. Maelstrom 4.0 (the main branch) needs SDL3 and SDL3_net. The source is under the GNU GPL (COPYING.txt, COPYING.GPL), the artwork and sounds under CC BY 3.0; the two Ambrosia documents COPYING.txt asks every distribution to carry are installed with the other documents.
- The repository carries a generated configure script whose config.sub is from 2001 and knows neither aarch64 nor x86_64. The build files are generated again the way upstream's autogen.sh does (aclocal, automake --foreign, autoconf), with current helper scripts.
- No test program is run: this is a cross build.
- AM_PATH_SDL2 asks sdl2-config, and the one on the build machine's PATH answers with the build machine's /usr/include/SDL2. Answer for the staging tree instead (SDL_net.h is in the same include/SDL2).
- The sources select their Unix code (path separator, the data directory, umask() for the score file) with "#ifdef unix", and stop with "Unspecified platform!" without it. GCC defines unix on Linux; the QNX compilers do not.
- By hand: the Makefile's own install rule copies the data files relative to the current directory (it only works when building in the source tree) and puts the program into the data directory. The programs go to bin/. The data files go where the program looks for them, $PREFIX/games/Maelstrom (LIBDIR, set by configure; the environment variable MAELSTROM_LIB names another directory). High scores and settings are kept per user (SDL_GetPrefPath).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH maelstrom`.

### 5. What it installs

48 files under `/usr/local`, 2 programs.

```
/usr/local/bin/Maelstrom
/usr/local/bin/Maelstrom-netd
```

The complete list is `stage/<arch>/.manifest/maelstrom` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa maelstrom
ls dists/8.0/*/ | grep '^maelstrom-'
```

This writes `maelstrom-<ver>-r0.tar.gz` (run time) and `maelstrom-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add maelstrom
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/maelstrom-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/maelstrom-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_maelstrom`](../../tests/src/) links maelstrom the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-maelstrom`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-maelstrom
/usr/local/bin/qnx-port-tests/test_maelstrom
```

```
== maelstrom ==
  ok   ...
PASS maelstrom
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_maelstrom` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_maelstrom`](../../tests/src/) -- a program linked against maelstrom the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -version: …
   - an unknown option: usage with -windowed, -volume and -player, exit 1
   - -checksum: …
   - …: its libraries load, libSDL2 and libSDL2_net among them (ldd)
   - …: checksum and size as upstream (…)
   - Images: 16 icons and 10 title pictures
   - license files and the two Ambrosia documents are installed
   - a new user: …
   - -volume 3 is saved and read back: …
   - settings file: …
   - -printscores: the heading and 10 entries
   - a score file with one entry: Qnxport, 12345 points, wave 7
   - Maelstrom-netd is up and waiting for players

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r0 | ❌ FAIL | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/maelstrom-3.0.7_git20251116-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/maelstrom-3.0.7_git20251116-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/maelstrom-3.0.7_git20251116-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/maelstrom-3.0.7_git20251116-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r0 | ❌ FAIL | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/maelstrom-3.0.7_git20251116-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/maelstrom-3.0.7_git20251116-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/maelstrom-3.0.7_git20251116-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | maelstrom 3.0.7_git20251116-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/maelstrom-3.0.7_git20251116-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.0.7-git-20251116**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add maelstrom=<version>`), sources in `ported/maelstrom/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates maelstrom`; port one with `scripts/port-update maelstrom`.

<details><summary>recipe.sh</summary>

```bash
# Maelstrom: the Asteroids-like arcade game Ambrosia Software published for
# the Macintosh in 1992, in Sam Lantinga's SDL port -- the original sprites,
# sounds and fonts (read from the Macintosh resource files the game ships),
# keyboard and joystick control, and network games for up to three players
# (Maelstrom-netd is the meeting-point server for them).
# The Maelstrom 3.0 line (SDL2, SDL2_net) at the commit QNX's "Building
# Maelstrom on QNX" codelab builds: the head of upstream's Maelstrom3
# branch, six commits after the release-3.0.7 tag. Maelstrom 4.0 (the
# main branch) needs SDL3 and SDL3_net.
# The source is under the GNU GPL (COPYING.txt, COPYING.GPL), the artwork
# and sounds under CC BY 3.0; the two Ambrosia documents COPYING.txt asks
# every distribution to carry are installed with the other documents.
VERSION=3.0.7-git-20251116; GIT=https://github.com/libsdl-org/Maelstrom.git; COMMIT=063c388fb6e4b7365d005cd25f56844ef94aca51
DEPS="sdl2 sdl2-net"
BUILDSYS=autotools
# The repository carries a generated configure script whose config.sub is
# from 2001 and knows neither aarch64 nor x86_64. The build files are
# generated again the way upstream's autogen.sh does (aclocal, automake
# --foreign, autoconf), with current helper scripts.
do_patch() {
  ( cd "$SRCROOT" && rm -f configure aclocal.m4 config.sub config.guess && \
    aclocal && automake --foreign --add-missing --copy --force-missing && autoconf )
}
# No test program is run: this is a cross build.
CONF_ARGS_EXTRA=( --disable-sdltest )
# AM_PATH_SDL2 asks sdl2-config, and the one on the build machine's PATH
# answers with the build machine's /usr/include/SDL2. Answer for the staging
# tree instead (SDL_net.h is in the same include/SDL2).
CONF_ENV=( SDL2_CONFIG="$RECIPE_DIR/maelstrom/files/sdl2-config-stage" )
# The sources select their Unix code (path separator, the data directory,
# umask() for the score file) with "#ifdef unix", and stop with "Unspecified
# platform!" without it. GCC defines unix on Linux; the QNX compilers do not.
CFLAGS_APPEND="-Dunix"
# By hand: the Makefile's own install rule copies the data files relative to
# the current directory (it only works when building in the source tree) and
# puts the program into the data directory.
# The programs go to bin/. The data files go where the program looks for
# them, $PREFIX/games/Maelstrom (LIBDIR, set by configure; the environment
# variable MAELSTROM_LIB names another directory). High scores and settings
# are kept per user (SDL_GetPrefPath).
do_install() {
  # The documents go with the data, not into share/doc: share/doc is packaged
  # in maelstrom-dev, and COPYING.txt wants the licence and Ambrosia documents
  # to stay with the game.
  local g="$STAGE$PREFIX/games/Maelstrom" d="$STAGE$PREFIX/games/Maelstrom/Docs"
  install -Dm755 "$B/Maelstrom" "$STAGE$PREFIX/bin/Maelstrom"
  install -Dm755 "$B/Maelstrom-netd" "$STAGE$PREFIX/bin/Maelstrom-netd"
  install -d "$g/Images" "$d"
  install -m644 "$S"/Images/*.bmp "$S"/Images/*.cicn "$g/Images/"
  install -m644 "$S/Maelstrom_Fonts" "$S/Maelstrom_Sounds" "$S/Maelstrom_Sprites" "$S/icon.bmp" "$S/icon.xpm" "$g/"
  install -m644 "$S"/README*.txt "$S/CREDITS.txt" "$S/COPYING.txt" "$S/COPYING.GPL" "$S"/Docs/*.txt "$d/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
