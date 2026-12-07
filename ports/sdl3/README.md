# sdl3 3.4.22

> Simple DirectMedia Layer 3, cross-platform multimedia and input library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/SDL.git (tag `release-3.4.22`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`libx11`](../libx11/) [`libxext`](../libxext/) [`libxcursor`](../libxcursor/) [`libxi`](../libxi/) [`libxfixes`](../libxfixes/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxscrnsaver`](../libxscrnsaver/) [`libxkbcommon`](../libxkbcommon/) [`libiconv`](../libiconv/) [`libxtst`](../libxtst/) |
| Run-time dependencies | [`libiconv`](../libiconv/) [`libx11`](../libx11/) [`libxcursor`](../libxcursor/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxscrnsaver`](../libxscrnsaver/) [`libxtst`](../libxtst/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdl3`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sdl3` (programs, shared libraries, run-time data) and `sdl3-dev` (headers, pkg-config/CMake files, static libraries; needs `sdl3`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sdl3`](https://openqnx.github.io/oss/package/x86_64/sdl3.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3.html)) · [`sdl3-dev`](https://openqnx.github.io/oss/package/x86_64/sdl3-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sdl3` (dependencies come along); one version: `apk add sdl3=<version>` | `apk del sdl3` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sdl3` (dependencies first) | `oss-get remove sdl3` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sdl3-dev` the same way, by its own name (`apk add sdl3-dev`, `oss-get install sdl3-dev`, by hand with its own file and list `sdl3-dev.list`); remove it before `sdl3`, which it needs.

```sh
# on the QNX target, as root
apk add sdl3 sdl3-dev
apk add qnx-test-sdl3 && /usr/local/bin/qnx-port-tests/test_sdl3    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sdl3 sdl3-dev qnx-test-sdl3
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sdl3.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sdl3.list
rm var/lib/manual/sdl3.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sdl3` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libx11 libxext libxcursor libxi libxfixes libxrandr libxrender libxscrnsaver libxkbcommon libiconv libxtst
```

<details><summary>Full build chain (33)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcursor`](../libxcursor/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxscrnsaver`](../libxscrnsaver/) [`libxtst`](../libxtst/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-3.4.22 --recurse-submodules --shallow-submodules \
    https://github.com/libsdl-org/SDL.git src/sdl3
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sdl3 < ports/sdl3/patches/0001-qnx8-use-alsa-not-qsa.patch
```

**[`0001-qnx8-use-alsa-not-qsa.patch`](patches/0001-qnx8-use-alsa-not-qsa.patch)** — QNX 8.0 has alsa-lib, not QSA -- do not force the QSA audio backend.

> CMakeLists.txt selects src/audio/qnx unconditionally for QNX.  That
> backend is written against <sys/asoundlib.h> and snd_pcm_open_preferred(),
> the QNX 6.x/7.x sound API.  QNX 8.0 replaced QSA with a real alsa-lib, so
> the header does not exist and the build stops at:
>
>     src/audio/qnx/SDL_qsa_audio.c:37:10: fatal error:
>         sys/asoundlib.h: No such file or directory
>
> CheckALSA() runs a few lines later and finds the alsa-lib that QNX 8 does
> ship, so the generic ALSA backend covers this platform properly.  Gating
> the QSA block on QNX_USE_QSA_AUDIO keeps it available for older QNX
> releases without breaking QNX 8.  Same change as the SDL2 recipe here.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sdl3 -B build/$QNX_ARCH/sdl3 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DSDL_SHARED=ON \
      -DSDL_STATIC=OFF \
      -DSDL_TEST_LIBRARY=OFF \
      -DSDL_TESTS=OFF \
      -DSDL_EXAMPLES=OFF \
      -DSDL_X11=ON \
      -DSDL_X11_SHARED=OFF \
      -DSDL_WAYLAND=OFF \
      -DSDL_KMSDRM=OFF \
      -DSDL_RPI=OFF \
      -DSDL_OPENGL=OFF \
      -DSDL_OPENGLES=OFF \
      -DSDL_VULKAN=OFF \
      -DSDL_PULSEAUDIO=OFF \
      -DSDL_ALSA=ON \
      -DSDL_ALSA_SHARED=OFF \
      -DSDL_JACK=OFF \
      -DSDL_PIPEWIRE=OFF \
      -DSDL_SNDIO=OFF \
      -DSDL_LIBUDEV=OFF \
      -DSDL_DBUS=OFF \
      -DSDL_IBUS=OFF
cmake --build build/$QNX_ARCH/sdl3 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdl3
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Also linked at run time (found by scripts/gen-dependency-index): libiconv libxtst
- X11, not Wayland -- the opposite of the SDL2 recipe here, and not a preference.  SDL3's Wayland check requires "wayland-egl" and "egl" in its pkg-config spec unconditionally (cmake/sdlchecks.cmake, CheckWayland), and there is no EGL in this tree: QNX has no Mesa, and its own EGL belongs to Screen, which is exactly the kind of SDP prebuilt this workspace must not link.  SDL3's X11 backend has no such requirement, and the full X11 client stack is staged -- so X11 is the backend that can actually be built from source here.  GL/GLES/Vulkan stay off for the same EGL reason; SDL3 keeps its software renderer, which is what runs.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sdl3`.

### 5. What it installs

85 files under `/usr/local`: 3 shared-library entries, 75 headers.

```
/usr/local/lib/libSDL3.so
/usr/local/lib/libSDL3.so.0
/usr/local/lib/libSDL3.so.0.4.22
```

The complete list is `stage/<arch>/.manifest/sdl3` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sdl3
ls dists/8.0/*/ | grep '^sdl3-'
```

This writes `sdl3-<ver>-r0.tar.gz` (run time) and `sdl3-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sdl3
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sdl3-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sdl3-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdl3`](../../tests/src/) links sdl3 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdl3`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdl3
/usr/local/bin/qnx-port-tests/test_sdl3
```

```
== sdl3 ==
  ok   ...
PASS sdl3
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdl3` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdl3`](../../tests/src/) -- a program linked against sdl3 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SDL major version 3
   - set video driver hint
   - SDL_Init(EVENTS)
   - SDL_RegisterEvents
   - SDL_PushEvent
   - user event polled back with its payload
   - properties set/get (number, string, float, bool, default)
   - hint round trip
   - SDL_crc32 check value
   - SDL_CreateSurface 32x16 RGBA8888
   - fill rect + read pixels inside and outside
   - scaled blit 2x, format conversion
   - scaled pixel lands at 2x position
   - SaveBMP into dynamic memory
   - LoadBMP back (BM magic, 32x16)
   - BMP round-trip pixel
   - SDL_CreateAudioStream S16 mono -> F32 stereo
   - sample values converted and duplicated
   - two threads, return codes, atomic sum 2000
   - video subsystem on the dummy driver
   - window + renderer
   - rendered pixels read back

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/sdl3-3.4.18-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/sdl3-3.4.18-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.18-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.20-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.20-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.22-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/sdl3-3.4.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/sdl3-3.4.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.20-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.20-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.22-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.4.22**. Kept from earlier: `3.4.18` ([recipe and patches](versions/3.4.18/)), `3.4.20` ([recipe and patches](versions/3.4.20/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdl3=<version>`), sources in `ported/sdl3/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdl3`; port one with `scripts/port-update sdl3`.

<details><summary>recipe.sh</summary>

```bash
VERSION=3.4.22; GIT=https://github.com/libsdl-org/SDL.git; REF=release-3.4.22
# Also linked at run time (found by scripts/gen-dependency-index): libiconv libxtst
DEPS="libx11 libxext libxcursor libxi libxfixes libxrandr libxrender libxscrnsaver libxkbcommon libiconv libxtst"
BUILDSYS=cmake
# X11, not Wayland -- the opposite of the SDL2 recipe here, and not a
# preference.  SDL3's Wayland check requires "wayland-egl" and "egl" in its
# pkg-config spec unconditionally (cmake/sdlchecks.cmake, CheckWayland), and
# there is no EGL in this tree: QNX has no Mesa, and its own EGL belongs to
# Screen, which is exactly the kind of SDP prebuilt this workspace must not
# link.  SDL3's X11 backend has no such requirement, and the full X11 client
# stack is staged -- so X11 is the backend that can actually be built from
# source here.  GL/GLES/Vulkan stay off for the same EGL reason; SDL3 keeps
# its software renderer, which is what runs.
CMAKE_ARGS_EXTRA=( -DSDL_SHARED=ON -DSDL_STATIC=OFF
                   -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF
                   -DSDL_X11=ON -DSDL_X11_SHARED=OFF -DSDL_WAYLAND=OFF
                   -DSDL_KMSDRM=OFF -DSDL_RPI=OFF
                   -DSDL_OPENGL=OFF -DSDL_OPENGLES=OFF -DSDL_VULKAN=OFF
                   -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=ON -DSDL_ALSA_SHARED=OFF
                   -DSDL_JACK=OFF -DSDL_PIPEWIRE=OFF -DSDL_SNDIO=OFF
                   -DSDL_LIBUDEV=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
