# sdl2 2.32.10

> Simple DirectMedia Layer 2, cross-platform multimedia and input library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/SDL.git (tag `release-2.32.10`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`libiconv`](../libiconv/) |
| Run-time dependencies | [`libiconv`](../libiconv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdl2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sdl2` (programs, shared libraries, run-time data) and `sdl2-dev` (headers, pkg-config/CMake files, static libraries; needs `sdl2`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sdl2`](https://openqnx.github.io/oss/package/x86_64/sdl2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl2.html)) · [`sdl2-dev`](https://openqnx.github.io/oss/package/x86_64/sdl2-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl2-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sdl2` (dependencies come along); one version: `apk add sdl2=<version>` | `apk del sdl2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sdl2` (dependencies first) | `oss-get remove sdl2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sdl2-dev` the same way, by its own name (`apk add sdl2-dev`, `oss-get install sdl2-dev`, by hand with its own file and list `sdl2-dev.list`); remove it before `sdl2`, which it needs.

```sh
# on the QNX target, as root
apk add sdl2 sdl2-dev
apk add qnx-test-sdl2 && /usr/local/bin/qnx-port-tests/test_sdl2    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sdl2 sdl2-dev qnx-test-sdl2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sdl2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sdl2.list
rm var/lib/manual/sdl2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sdl2` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libiconv
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-2.32.10 --recurse-submodules --shallow-submodules \
    https://github.com/libsdl-org/SDL.git src/sdl2
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sdl2 < ports/sdl2/patches/0001-qnx8-use-alsa-not-qsa.patch
patch -p1 -d src/sdl2 < ports/sdl2/patches/0002-qnx-screen-video-driver.patch
```

**[`0001-qnx8-use-alsa-not-qsa.patch`](patches/0001-qnx8-use-alsa-not-qsa.patch)** — SDL2: use the ALSA backend on QNX 8.0.

> The QSA backend targets the <sys/asoundlib.h> of QNX 6.x/7.x. QNX 8.0 ships
> alsa-lib (<alsa/asoundlib.h>, libasound.so.5), which SDL's generic ALSA backend
> uses; keep QSA behind QNX_USE_QSA_AUDIO.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

**[`0002-qnx-screen-video-driver.patch`](patches/0002-qnx-screen-video-driver.patch)** — SDL2: make the QNX Screen video driver usable on QNX 8.0

> SDL's QNX Screen driver (src/video/qnx, contributed by BlackBerry in 2017)
> compiles on QNX 8.0 but cannot carry an application: no display mode
> (SDL_GetDesktopDisplayMode() is 0x0, so fullscreen and SDL_GetClosestDisplayMode
> fail), keyboard events only (no pointer, close or focus), letters missing from
> the key map and no text input, a software buffer that never follows a
> resize, and an OpenGL ES path the SDP 8 EGL rejects: it creates the window
> in a format derived from bit depths (EGL wants the config's native visual,
> else "can't create window buffers", EGL_BAD_NATIVE_WINDOW), takes the first
> config (on virgl a 10-bit RGBX1010102 one Screen cannot allocate, ENOTSUP),
> ignores SDL_GL_SetAttribute(), and resolves core GLES entry points through
> eglGetProcAddress() only. It also always creates a Screen context, so a
> headless target got an init failure instead of the next driver.
>
> This makes it a working driver: the context is probed in createDevice (no
> Screen: SDL moves on); one display with the size Screen reports (desktop
> mode, display modes, fullscreen windows); pointer, touch, wheel, close and
> focus events; key caps for all PC keys plus text input from the symbol;
> window position, title (ID string), resize of software and GLES buffers
> (EGL surface rebuilt); EGL configs chosen with the GL attributes, 8 bits per
> channel first, in their native visual; GLES 1/2/3 contexts by the requested
> version, shared contexts, desktop GL refused (ES only); libGLESv2.so.1 opened
> for the core functions; errors reported through SDL_SetError.

Touches: `src/video/qnx/gl.c`, `src/video/qnx/keyboard.c`, `src/video/qnx/sdl_qnx.h`, `src/video/qnx/video.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sdl2 -B build/$QNX_ARCH/sdl2 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DSDL_SHARED=ON \
      -DSDL_STATIC=OFF \
      -DSDL_TEST=OFF \
      -DSDL_X11=OFF \
      -DSDL_WAYLAND=OFF \
      -DSDL_KMSDRM=OFF \
      -DSDL_RPI=OFF \
      -DSDL_OPENGL=OFF \
      -DSDL_OPENGLES=ON \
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
cmake --build build/$QNX_ARCH/sdl2 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdl2
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sdl2-compat installs the same libSDL2-2.0 and headers: install one or the other.
- SDL_iconv links the libiconv built here (libiconv.so.2).
- Video: SDL's QNX Screen driver ("qnx"), with OpenGL ES 2 through the SDP's EGL/GLESv2 -- the way the SDP's own gles2-gears draws, on Screen directly, with or without a Wayland compositor running. CheckQNXScreen needs EGL (SDL_OPENGLES=ON finds the SDP's <EGL/egl.h>, <GLES2/gl2.h>); libSDL2 links libscreen.so.1 and libEGL.so.1 and loads libGLESv2.so.1 at run time (QNX OS libraries: the screen images have them in /system/lib, target-bootstrap copies them to the vanilla ones). Patch 0002 makes the 2017 driver usable (display mode, pointer/close/focus events, more keys and text input, resizable framebuffers, GLES entry points). Wayland stays off: SDL2's Wayland driver presents only through EGL on the wl_display, which the SDP's Screen-only EGL cannot do, and Mesa's EGL is renamed and kept out of library paths (ports/mesa/README.md); built, it would be picked first under labwc and fail at window creation. SDL_VIDEODRIVER=offscreen|dummy for headless use; with no Screen running the qnx driver steps aside.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sdl2`.

### 5. What it installs

95 files under `/usr/local`: 4 shared-library entries, 1 programs, 79 headers.

```
/usr/local/lib/libSDL2-2.0.so
/usr/local/lib/libSDL2-2.0.so.0
/usr/local/lib/libSDL2-2.0.so.0.3200.10
/usr/local/lib/libSDL2.so
/usr/local/bin/sdl2-config
```

The complete list is `stage/<arch>/.manifest/sdl2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sdl2
ls dists/8.0/*/ | grep '^sdl2-'
```

This writes `sdl2-<ver>-r0.tar.gz` (run time) and `sdl2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sdl2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sdl2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sdl2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdl2`](../../tests/src/) links sdl2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdl2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdl2
/usr/local/bin/qnx-port-tests/test_sdl2
```

```
== sdl2 ==
  ok   ...
PASS sdl2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdl2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdl2`](../../tests/src/) -- a program linked against sdl2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SDL_Init(TIMER|EVENTS)
   - SDL_AddTimer
   - timer callback fired
   - performance counter advances
   - SDL_GetTicks64
   - SDL_PushEvent
   - SDL_PollEvent
   - the event round-tripped
   - SDL_RWFromMem
   - SDL_RWwrite
   - SDL_RWseek
   - SDL_RWread
   - SDL_Swap32
   - SDL_GetCPUCount
   - at least one video driver is compiled in
   - the QNX Screen video driver (\"qnx\") is built
   - at least one audio driver is compiled in
   - the ALSA backend is built (QNX 8 ships alsa-lib, not QSA)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64 virt, vanilla mkqnximage image | apk:local-dists | sdl2 2.32.10-r0 | ✅ PASS | 2026-10-30 | [log](../../tests/logs/aarch64le/sdl2-2.32.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl2 2.32.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/sdl2-2.32.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl2 2.32.10-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/sdl2-2.32.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2 2.32.10-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-2.32.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2 2.32.10-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-2.32.10-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl2 2.32.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/sdl2-2.32.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl2 2.32.10-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/sdl2-2.32.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2 2.32.10-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/sdl2-2.32.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2 2.32.10-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/sdl2-2.32.10-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.32.10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdl2=<version>`), sources in `ported/sdl2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdl2`; port one with `scripts/port-update sdl2`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.32.10; GIT=https://github.com/libsdl-org/SDL.git; REF=release-2.32.10
# sdl2-compat installs the same libSDL2-2.0 and headers: install one or the other.
CONFLICTS="sdl2-compat"
# SDL_iconv links the libiconv built here (libiconv.so.2).
DEPS="libiconv"
# Video: SDL's QNX Screen driver ("qnx"), with OpenGL ES 2 through the SDP's
# EGL/GLESv2 -- the way the SDP's own gles2-gears draws, on Screen directly,
# with or without a Wayland compositor running. CheckQNXScreen needs EGL
# (SDL_OPENGLES=ON finds the SDP's <EGL/egl.h>, <GLES2/gl2.h>); libSDL2 links
# libscreen.so.1 and libEGL.so.1 and loads libGLESv2.so.1 at run time (QNX
# OS libraries: the screen images have them in /system/lib, target-bootstrap
# copies them to the vanilla ones). Patch 0002 makes the 2017 driver usable
# (display mode, pointer/close/focus events, more keys and text input,
# resizable framebuffers, GLES entry points). Wayland stays off: SDL2's
# Wayland driver presents only through EGL on the wl_display, which the SDP's
# Screen-only EGL cannot do, and Mesa's EGL is renamed and kept out of
# library paths (ports/mesa/README.md); built, it would be picked first under
# labwc and fail at window creation. SDL_VIDEODRIVER=offscreen|dummy for
# headless use; with no Screen running the qnx driver steps aside.
CMAKE_ARGS_EXTRA=( -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST=OFF
                   -DSDL_X11=OFF -DSDL_WAYLAND=OFF
                   -DSDL_KMSDRM=OFF -DSDL_RPI=OFF -DSDL_OPENGL=OFF -DSDL_OPENGLES=ON
                   -DSDL_VULKAN=OFF -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=ON -DSDL_ALSA_SHARED=OFF
                   -DSDL_JACK=OFF -DSDL_PIPEWIRE=OFF -DSDL_SNDIO=OFF
                   -DSDL_LIBUDEV=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
