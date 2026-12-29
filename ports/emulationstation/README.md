# emulationstation 2.11-git-20241212

> Graphical front-end for browsing and launching emulated games

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/RetroPie/EmulationStation.git |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`sdl2`](../sdl2/) [`freeimage`](../freeimage/) [`freetype`](../freetype/) [`curl`](../curl/) [`pugixml`](../pugixml/) [`rapidjson`](../rapidjson/) [`nanosvg`](../nanosvg/) [`vlc`](../vlc/) |
| Run-time dependencies | [`curl`](../curl/) [`freeimage`](../freeimage/) [`freetype`](../freetype/) [`pugixml`](../pugixml/) [`sdl2`](../sdl2/) [`vlc`](../vlc/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_emulationstation`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `emulationstation`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`emulationstation`](https://openqnx.github.io/oss/package/x86_64/emulationstation.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/emulationstation.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add emulationstation` (dependencies come along); one version: `apk add emulationstation=<version>` | `apk del emulationstation` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install emulationstation` (dependencies first) | `oss-get remove emulationstation` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-emulationstation && /usr/local/bin/qnx-port-tests/test_emulationstation    # its on-target test, from tests-8.0.6-<arch>
apk del emulationstation qnx-test-emulationstation
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/emulationstation.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/emulationstation.list
rm var/lib/manual/emulationstation.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild emulationstation` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (39 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sdl2 freeimage freetype curl pugixml rapidjson nanosvg vlc
```

<details><summary>Full build chain (39)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`expat`](../expat/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`fontconfig`](../fontconfig/) [`freeimage`](../freeimage/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libbluray`](../libbluray/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libxml2`](../libxml2/) [`lz4`](../lz4/) [`nanosvg`](../nanosvg/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`opus`](../opus/) [`pugixml`](../pugixml/) [`python3`](../python3/) [`rapidjson`](../rapidjson/) [`readline`](../readline/) [`sdl2`](../sdl2/) [`sqlite`](../sqlite/) [`vlc`](../vlc/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/RetroPie/EmulationStation.git src/emulationstation
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/emulationstation < ports/emulationstation/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/emulationstation < ports/emulationstation/patches/0002-resources-in-share-display-size.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — QNX related changes to commandline and filesystem utils

> Imported from qnx-ports/EmulationStation (51b6f4162d8e...qnx_master); original authorship kept.
>
>
> ---
>  CMakeLists.txt                       | 17 ++++++++++++++---
>  es-app/src/ScraperCmdLine.cpp        |  2 +-
>  es-core/src/utils/FileSystemUtil.cpp |  9 +++++++++
>  3 files changed, 24 insertions(+), 4 deletions(-)

Touches: `CMakeLists.txt`, `es-app/src/ScraperCmdLine.cpp`, `es-core/src/utils/FileSystemUtil.cpp`, `CMakeLists.txt`, `es-app/src/main.cpp`, `es-app/src/views/SystemView.cpp` … · Upstream status: QNX-specific (carried in the qnx-ports fork)

**[`0002-resources-in-share-display-size.patch`](patches/0002-resources-in-share-display-size.patch)** — EmulationStation: find resources/ in <prefix>/share; size from the display

> EmulationStation finds its resources/ (fonts, icons, the help and busy
> graphics) only in ~/.emulationstation, next to the executable and in the
> working directory -- a RetroPie install keeps the binary and resources/
> together in /opt/retropie/supplementary/emulationstation. Installed as a
> package (bin/emulationstation, data in share/), none of those exist, and
> the first Font it builds (Window::init) dereferences a face FreeType never
> loaded ("Error - File type unknown!", then SIGSEGV in FT_Get_Char_Index).
> Also look in <exe dir>/../share/emulationstation/resources, where the
> recipe installs them -- with the executable's directory found on QNX too:
> it has no /proc/self/exe link (the path is the contents of
> /proc/self/exefile), and the argv[0] fallback of a program started through
> PATH ("emulationstation") resolved against the working directory.
>
> And take the window and screen size from the display again (0 = SDL's
> desktop mode), as upstream does: patch 0001 fixed them at 1920x1080 for a
> Screen driver that reported no display mode. With SDL2's QNX driver now
> reporting the real one, a fixed 1920x1080 made a fullscreen window the
> display's size (1280x800 on the QEMU images) while ES laid out and set its
> GL viewport for 1920x1080 -- everything off-centre and cut off.
> --resolution W H still sets a size.

Touches: `es-core/src/resources/ResourceManager.cpp`, `es-core/src/Settings.cpp`, `es-core/src/utils/FileSystemUtil.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/emulationstation; B=build/$QNX_ARCH/emulationstation; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  install -d "$STAGE$PREFIX/share/emulationstation"
  cp -a "$S/resources" "$STAGE$PREFIX/share/emulationstation/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- EmulationStation, RetroPie's game browser, at the upstream commit qnx-ports' port is based on (patches/: QNX support). Uses GLES2 (from the QNX SDP) and SDL2. Part of the RetroPie stack.
- Its resources/ (fonts, icons, help and busy graphics: without them the first Font dereferences a face FreeType never loaded and ES crashes) go to share/emulationstation/, where patches/0002 makes it look.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH emulationstation`.

### 5. What it installs

69 files under `/usr/local`, 1 programs.

```
/usr/local/bin/emulationstation
```

The complete list is `stage/<arch>/.manifest/emulationstation` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa emulationstation
ls dists/8.0/*/ | grep '^emulationstation-'
```

This writes `emulationstation-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add emulationstation
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/emulationstation-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/emulationstation-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_emulationstation`](../../tests/src/) links emulationstation the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-emulationstation`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-emulationstation
/usr/local/bin/qnx-port-tests/test_emulationstation
```

```
== emulationstation ==
  ok   ...
PASS emulationstation
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_emulationstation` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_emulationstation`](../../tests/src/) -- a program linked against emulationstation the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --help: $(echo
   - --help lists --resolution and --windowed
   - started: es_log.txt has '$(awk '/EmulationStation - v/ {sub(/^.*EmulationStation/
   - stopped by itself without a display (rc=…)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | emulationstation 2.11_git20241212-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/emulationstation-2.11_git20241212-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | emulationstation 2.11_git20241212-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/emulationstation-2.11_git20241212-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | emulationstation 2.11_git20241212-r2 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/emulationstation-2.11_git20241212-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | emulationstation 2.11_git20241212-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/emulationstation-2.11_git20241212-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | emulationstation 2.11_git20241212-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/emulationstation-2.11_git20241212-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | emulationstation 2.11_git20241212-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/emulationstation-2.11_git20241212-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | emulationstation 2.11_git20241212-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/emulationstation-2.11_git20241212-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | emulationstation 2.11_git20241212-r2 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/emulationstation-2.11_git20241212-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | emulationstation 2.11_git20241212-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/emulationstation-2.11_git20241212-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | emulationstation 2.11_git20241212-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/emulationstation-2.11_git20241212-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.11-git-20241212**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add emulationstation=<version>`), sources in `ported/emulationstation/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates emulationstation`; port one with `scripts/port-update emulationstation`.

<details><summary>recipe.sh</summary>

```bash
# EmulationStation, RetroPie's game browser, at the upstream commit qnx-ports'
# port is based on (patches/: QNX support). Uses GLES2 (from the QNX SDP) and
# SDL2. Part of the RetroPie stack.
VERSION=2.11-git-20241212; GIT=https://github.com/RetroPie/EmulationStation.git; COMMIT=51b6f4162d8e89be2ef7a2c9d7c232ac5b31022b
DEPS="sdl2 freeimage freetype curl pugixml rapidjson nanosvg vlc"
CMAKE_ARGS_EXTRA=( -DGLES=ON -DCMAKE_NO_SYSTEM_FROM_IMPORTED=ON -DCPU="$QNX_CPU"
                   -DSDL2_LIBRARY="$STAGE$PREFIX/lib/libSDL2.so" -DSDL2_INCLUDE_DIR="$STAGE$PREFIX/include/SDL2"
                   -DSDL2MAIN_LIBRARY="$STAGE$PREFIX/lib/libSDL2main.a" -DSDL2_NO_DEFAULT_PATH=ON
                   -DFreeImage_LIBRARY="$STAGE$PREFIX/lib/libfreeimage.so" -DFreeImage_INCLUDE_DIR="$STAGE$PREFIX/include" )
# Its resources/ (fonts, icons, help and busy graphics: without them the
# first Font dereferences a face FreeType never loaded and ES crashes) go to
# share/emulationstation/, where patches/0002 makes it look.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  install -d "$STAGE$PREFIX/share/emulationstation"
  cp -a "$S/resources" "$STAGE$PREFIX/share/emulationstation/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
