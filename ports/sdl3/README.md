# sdl3 3.4.22

> Simple DirectMedia Layer 3, cross-platform multimedia and input library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/SDL.git (tag `release-3.4.22`) |
| Build system | CMake |
| QNX patches | 8 |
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
apk add qnx-test-sdl3 && /usr/local/bin/qnx-port-tests/test_sdl3    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sdl3 sdl3-dev qnx-test-sdl3
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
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

8 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sdl3 < ports/sdl3/patches/0001-qnx8-use-alsa-not-qsa.patch
patch -p1 -d src/sdl3 < ports/sdl3/patches/0002-qnx-screen-video-driver.patch
patch -p1 -d src/sdl3 < ports/sdl3/patches/0003-qnx-screen-before-x11.patch
patch -p1 -d src/sdl3 < ports/sdl3/patches/0004-x11-no-egl-on-qnx.patch
patch -p1 -d src/sdl3 < ports/sdl3/patches/0005-qnx-screen-load-at-run-time.patch
patch -p1 -d src/sdl3 < ports/sdl3/patches/0006-qnx-screen-touch-events.patch
patch -p1 -d src/sdl3 < ports/sdl3/patches/0007-qnx-screen-hidden-windows.patch
patch -p1 -d src/sdl3 < ports/sdl3/patches/0008-qnx-screen-display-refresh-rate.patch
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

**[`0002-qnx-screen-video-driver.patch`](patches/0002-qnx-screen-video-driver.patch)** — SDL3: make the QNX Screen video driver build and work on QNX 8.0

> Why: SDL3's QNX Screen driver (src/video/qnx, contributed by BlackBerry in
> 2017 and only renamed for SDL3) does not compile against SDL3 3.4 and could
> not carry an application if it did. SDL_qnx.h declares glDeleteContext() as
> void while SDL_qnxgl.c defines it bool; window->internal is a window_impl_t,
> not the SDL_WindowData SDL3 stores; glGetConfig() returns bool but is
> tested "< 0", so a failure went unnoticed. Behind that are the defects the
> SDL2 port fixed for QNX 8.0 (ports/sdl2 patch 0002): no display mode (the
> display is 0x0, so fullscreen and window placement fail), keyboard events
> only (no pointer, wheel, touch, close or focus), letters missing from the
> key map and no text input, a software buffer that never follows a resize,
> and an OpenGL ES path the SDP 8 EGL rejects -- a window format derived from
> bit depths instead of the config's native visual (EGL_BAD_NATIVE_WINDOW),
> the first config taken (a 10-bit one with some drivers, which Screen cannot
> allocate), SDL_GL_SetAttribute() ignored, and core GLES functions looked up
> through eglGetProcAddress() only. It also always created a Screen context
> in VideoInit, so a target without Screen failed SDL_Init(VIDEO) instead of
> moving on to the next driver.
>
> This carries the SDL2 driver's fixes over to SDL3's video device
> interface: the Screen context is probed in createDevice (no Screen: NULL,
> SDL tries the next driver); one display with the size Screen reports, as
> desktop and fullscreen mode; a keyboard and a mouse; pointer, touch (as the
> left button), wheel, close (SDL_EVENT_WINDOW_CLOSE_REQUESTED) and focus
> events; key caps for all PC keys and text input from the symbol; window
> position, title (ID string), size with RESIZED/MOVED events as SDL3 expects
> from SetWindowSize/SetWindowPosition, fullscreen by covering the display;
> software buffers reallocated at the new size, GLES buffers and the EGL
> surface rebuilt; EGL configs chosen with the GL attributes, 8 bits per
> channel first, in their native visual; GLES 1/2/3 contexts by the requested
> version, shared contexts, desktop GL refused (ES only); libGLESv2.so.1
> opened for the core functions (SDL_OPENGL_LIBRARY overrides it); the EGL
> surface exposed through GL_GetEGLSurface; errors reported through
> SDL_SetError. Window data is struct SDL_WindowData, the SDL3 convention.

Touches: `src/video/qnx/SDL_qnx.h`, `src/video/qnx/SDL_qnxgl.c`, `src/video/qnx/SDL_qnxkeyboard.c`, `src/video/qnx/SDL_qnxvideo.c` · Upstream status: QNX-specific

**[`0003-qnx-screen-before-x11.patch`](patches/0003-qnx-screen-before-x11.patch)** — SDL3: try the QNX Screen video driver before X11

> Why: on QNX this SDL3 is built with two window systems, the QNX Screen
> driver and X11 (kept for programs that run under an X server). SDL tries
> drivers in the order of its bootstrap table, where X11 comes first and QNX
> near the end: wherever DISPLAY is set (an X server or Xwayland running on
> top of Screen), every SDL3 program -- and every SDL2 program through
> sdl2-compat -- would open an X11 window, without OpenGL ES (QNX's EGL
> cannot take an X11 window) and differently from the SDL2 port, which uses
> Screen. Screen is QNX's native window system; it is tried first now. With
> no Screen running the qnx driver steps aside and X11 is next, so a headless
> or X-only setup behaves as before; SDL_VIDEO_DRIVER=x11 picks X11 on
> purpose.

Touches: `src/video/SDL_video.c` · Upstream status: QNX-specific

**[`0004-x11-no-egl-on-qnx.patch`](patches/0004-x11-no-egl-on-qnx.patch)** — SDL3: no EGL for the X11 driver on QNX

> Why: building the QNX Screen driver needs SDL_OPENGLES=ON, which defines
> SDL_VIDEO_OPENGL_EGL for the whole library, and SDL3's X11 driver then
> offers OpenGL ES through EGL: SDL_EGL_LoadLibrary() opens libEGL.so.1 --
> on QNX that is Screen's EGL -- and hands it the X11 Display pointer as the
> native display. QNX's EGL knows Screen displays and windows only; what it
> does with an Xlib pointer is undefined (at best EGL_NO_DISPLAY, at worst a
> crash inside libEGL), and SDL's renderer probes it on every X11 window
> (the GLES2 renderer is tried before the software one). This keeps X11 on
> QNX as it was built before (no GL): without GL entry points SDL refuses an
> OpenGL window up front, and the renderer falls back to software without
> tearing down the window. OpenGL ES on QNX is the qnx (Screen) driver's.

Touches: `src/video/x11/SDL_x11video.c` · Upstream status: QNX-specific

**[`0005-qnx-screen-load-at-run-time.patch`](patches/0005-qnx-screen-load-at-run-time.patch)** — SDL3: open QNX Screen and EGL at run time instead of linking them

> Why: with the Screen driver linked the usual way, libSDL3.so lists
> libscreen.so.1 and libEGL.so.1 as needed libraries, and the QNX loader
> refuses to start a process when a needed library is missing. Every SDL3
> program -- also the ones that only use audio, events or surfaces, SDL2
> programs through sdl2-compat, and the SDL3_image/mixer/net/ttf libraries --
> then fails to load on a target that has no Screen libraries, although the
> X11, offscreen and dummy video drivers would work there.
>
> The driver now opens the two libraries itself, the way SDL's X11 driver
> opens Xlib when built with SDL_X11_SHARED: the Screen and EGL functions it
> calls are looked up once into a table of pointers (SDL_qnx.h; macros keep
> the call sites as they were). libscreen.so.1 is opened when the driver is
> probed, libEGL.so.1 the first time OpenGL ES is asked for; a program that
> never asks never loads it.
>
> Before dlopen() the driver checks that the Screen service is there
> (/dev/screen) and that the library file exists in LD_LIBRARY_PATH or the
> system library path (confstr(_CS_LIBPATH)), and opens it by that full
> path. This is on purpose: the loader of QNX 8.0 can end the process,
> instead of returning NULL, when a dlopen() runs into a missing library,
> and QNX's EGL exits when there is no Screen to connect to. Without Screen
> the loader is not called at all; the driver reports itself unavailable and
> SDL moves on to the next one (X11), exactly as before for a target where
> Screen is installed but not running. The libraries are opened globally, as
> linking them would, because the graphics drivers EGL loads resolve Screen
> and EGL functions from them, and they stay loaded until the process ends.
>
> EGL entry points that could be reached without a loaded EGL (swap, swap
> interval, GetProcAddress) now check for it first.
>
> CMake no longer adds "screen" and "EGL" to the link line; the headers are
> still required at build time.

Touches: `cmake/sdlchecks.cmake`, `src/video/qnx/SDL_qnx.h`, `src/video/qnx/SDL_qnxgl.c`, `src/video/qnx/SDL_qnxvideo.c` · Upstream status: QNX-specific

**[`0006-qnx-screen-touch-events.patch`](patches/0006-qnx-screen-touch-events.patch)** — SDL3: QNX Screen touch contacts as SDL finger events

> Why: the QNX Screen driver turned every touch contact into the left mouse
> button. A program got no SDL_EVENT_FINGER_* events and no touch device from
> SDL_GetTouchDevices(), so nothing written for a touch screen (two-finger
> gestures, a second finger while the first is down, "is this a touch
> target?") worked, and a second contact moved the one mouse pointer back
> and forth between the fingers. The touch path also shared the mouse's
> button state, so a touch while a mouse button was held released that
> button.
>
> Screen's multi-touch events are now passed on as SDL fingers: one finger
> per Screen contact id (SCREEN_PROPERTY_TOUCH_ID), the position in the
> window scaled to 0..1 as SDL expects from a touch screen. The touch device
> is added with the first contact, because only then is it known that the
> target has a touch screen. Programs that only read the mouse keep working:
> SDL itself makes mouse events from the first finger
> (SDL_HINT_TOUCH_MOUSE_EVENTS, on by default), as it does on every other
> touch platform. A release for a window that no longer exists cancels the
> finger, so that it does not stay down in SDL's bookkeeping, and releases
> the left button SDL pressed for that finger: SDL does not do that itself
> when the event has no window, and the button would read as held and
> swallow the press of the next touch.

Touches: `src/video/qnx/SDL_qnxvideo.c` · Upstream status: QNX-specific

**[`0007-qnx-screen-hidden-windows.patch`](patches/0007-qnx-screen-hidden-windows.patch)** — SDL3: keep hidden windows off the QNX Screen display

> Why: a window created with SDL_WINDOW_HIDDEN appeared on the display as
> soon as its first frame was posted. A Screen window is visible from the
> start (SCREEN_PROPERTY_VISIBLE defaults to on) and the driver only changed
> that in its show and hide functions, which SDL does not call for a window
> that is created hidden. Programs create hidden windows to render off the
> display, or to set a window up completely before it is shown.
>
> The Screen window is now created invisible. SDL calls the driver's show
> function right after creation for every window that was not asked to be
> hidden, also when it re-creates a window (to switch it to OpenGL ES for the
> renderer), so ordinary windows appear as before.

Touches: `src/video/qnx/SDL_qnxvideo.c` · Upstream status: QNX-specific

**[`0008-qnx-screen-display-refresh-rate.patch`](patches/0008-qnx-screen-display-refresh-rate.patch)** — SDL3: report the display's refresh rate under QNX Screen

> Why: the driver reported 60 Hz for the display whatever it runs at. SDL
> gives that number to programs (SDL_GetDesktopDisplayMode(),
> SDL_GetCurrentDisplayMode()) and they pace their frames by it; on a 50 Hz
> or a 75 Hz panel that is the wrong pace.
>
> The refresh rate is now read from the mode Screen reports for the display
> (SCREEN_PROPERTY_MODE). 60 Hz remains the answer where Screen gives no
> usable value. screen_get_display_property_pv() joins the functions the
> driver looks up in libscreen.so.1 at run time.

Touches: `src/video/qnx/SDL_qnx.h`, `src/video/qnx/SDL_qnxvideo.c` · Upstream status: QNX-specific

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
cmake --build build/$QNX_ARCH/sdl3 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdl3
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Also linked at run time (found by scripts/gen-dependency-index): libiconv libxtst
- Video: SDL's QNX Screen driver ("qnx") first, with OpenGL ES through the SDP's EGL/GLESv2 -- the SDL2 recipe's driver (patch 0002 brings its fixes to SDL3's driver interface; as shipped, src/video/qnx does not even compile against SDL3). CheckQNXScreen needs EGL, so SDL_OPENGLES=ON: it finds the SDP's <EGL/egl.h>, <GLES2/gl2.h> and <screen/screen.h>. It also builds SDL3's GLES2 renderer. libSDL3 does not link libscreen.so.1, libEGL.so.1 or libGLESv2.so.1 (patch 0005): the qnx driver opens them at run time, and only where the Screen service runs (/dev/screen) and the library file is in the library path. The QNX loader does not start a process whose needed library is missing, so this is what lets SDL3 -- and sdl2-compat and the SDL3_* libraries on top of it -- load on a target without the Screen libraries. X11 stays built, after Screen (patch 0003 moves "qnx" ahead of "x11" in SDL's driver list): with no Screen running the qnx driver steps aside and X11 is next (it needs DISPLAY), and SDL_VIDEO_DRIVER=x11 picks it on purpose (programs under an X server). Its windows have no OpenGL ES -- QNX's EGL takes Screen windows only -- so X11 draws with the software renderer, as before. SDL never picks offscreen or dummy by itself (they must be named); SDL_VIDEO_DRIVER=qnx,x11,offscreen spells out the whole chain. Wayland stays off: SDL3's Wayland check requires "wayland-egl" and an EGL that presents on a wl_display, which the SDP's Screen-only EGL cannot do (and Mesa's EGL is kept out of library paths, ports/mesa/README.md). Desktop GL and Vulkan stay off. Headless: SDL_VIDEO_DRIVER=dummy|offscreen.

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

[`test_sdl3`](../../tests/src/) links sdl3 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdl3`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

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

   - libscreen is not mapped before the qnx driver is used (not a needed library)
   - the offscreen driver initialises by name
   - the dummy driver initialises again after SDL_Quit
   - no Screen: the qnx driver steps aside and the next one (dummy) comes up
   - no Screen: \"qnx\" alone fails SDL_Init(VIDEO), the process goes on
   - no Screen: libscreen was never opened
   - Screen: \"qnx,dummy\" brings up qnx (or dummy if Screen refuses)
   - Screen: libscreen opened at run time by the qnx driver
   - Screen: the chain qnx,x11,dummy ends on one of the three
   - no Screen: the chain moves on to x11 (or dummy if the X server refuses)
   - no Screen, no DISPLAY: the chain qnx,x11,dummy ends on dummy
   - no Screen, no DISPLAY, no hint: SDL_Init(VIDEO) returns an error, the process goes on
   - no hint: qnx or x11 comes up, or an error is returned
   - the dummy driver still initialises afterwards
   - Screen: video driver is qnx
   - Screen: the display has a desktop mode
   - Screen: the desktop mode has a refresh rate
   - Screen: no touch device is listed before a contact
   - Screen: hidden window created
   - Screen: the window is flagged hidden
   - Screen: hidden window surface 48x32
   - Screen: a frame is posted to the hidden window
   - Screen: the hidden window shows on request
   - Screen: shown window is not flagged hidden
   - Screen: the window hides again
   - ... and 41 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/sdl3-3.4.18-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/sdl3-3.4.18-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.18-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.20-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.20-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.22-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.22-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.22-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r3 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-3.4.22-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/sdl3-3.4.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/sdl3-3.4.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.18-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.18-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.20-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.20-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.20-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r0 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.22-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.22-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.22-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3 3.4.22-r3 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/sdl3-3.4.22-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.4.22**. Kept from earlier: `3.4.18` ([recipe and patches](versions/3.4.18/)), `3.4.20` ([recipe and patches](versions/3.4.20/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdl3=<version>`), sources in `ported/sdl3/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdl3`; port one with `scripts/port-update sdl3`.

<details><summary>recipe.sh</summary>

```bash
VERSION=3.4.22; GIT=https://github.com/libsdl-org/SDL.git; REF=release-3.4.22
# Also linked at run time (found by scripts/gen-dependency-index): libiconv libxtst
DEPS="libx11 libxext libxcursor libxi libxfixes libxrandr libxrender libxscrnsaver libxkbcommon libiconv libxtst"
BUILDSYS=cmake
# Video: SDL's QNX Screen driver ("qnx") first, with OpenGL ES through the
# SDP's EGL/GLESv2 -- the SDL2 recipe's driver (patch 0002 brings its fixes
# to SDL3's driver interface; as shipped, src/video/qnx does not even
# compile against SDL3). CheckQNXScreen needs EGL, so SDL_OPENGLES=ON: it
# finds the SDP's <EGL/egl.h>, <GLES2/gl2.h> and <screen/screen.h>. It also
# builds SDL3's GLES2 renderer.
# libSDL3 does not link libscreen.so.1, libEGL.so.1 or libGLESv2.so.1 (patch
# 0005): the qnx driver opens them at run time, and only where the Screen
# service runs (/dev/screen) and the library file is in the library path.
# The QNX loader does not start a process whose needed library is missing,
# so this is what lets SDL3 -- and sdl2-compat and the SDL3_* libraries on
# top of it -- load on a target without the Screen libraries.
# X11 stays built, after Screen (patch 0003 moves "qnx" ahead of "x11" in
# SDL's driver list): with no Screen running the qnx driver steps aside and
# X11 is next (it needs DISPLAY), and SDL_VIDEO_DRIVER=x11 picks it on
# purpose (programs under an X server). Its windows have no OpenGL ES -- QNX's EGL takes Screen
# windows only -- so X11 draws with the software renderer, as before.
# SDL never picks offscreen or dummy by itself (they must be named);
# SDL_VIDEO_DRIVER=qnx,x11,offscreen spells out the whole chain.
# Wayland stays off: SDL3's Wayland check requires "wayland-egl" and an EGL
# that presents on a wl_display, which the SDP's Screen-only EGL cannot do
# (and Mesa's EGL is kept out of library paths, ports/mesa/README.md).
# Desktop GL and Vulkan stay off. Headless: SDL_VIDEO_DRIVER=dummy|offscreen.
CMAKE_ARGS_EXTRA=( -DSDL_SHARED=ON -DSDL_STATIC=OFF
                   -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF
                   -DSDL_X11=ON -DSDL_X11_SHARED=OFF -DSDL_WAYLAND=OFF
                   -DSDL_KMSDRM=OFF -DSDL_RPI=OFF
                   -DSDL_OPENGL=OFF -DSDL_OPENGLES=ON -DSDL_VULKAN=OFF
                   -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=ON -DSDL_ALSA_SHARED=OFF
                   -DSDL_JACK=OFF -DSDL_PIPEWIRE=OFF -DSDL_SNDIO=OFF
                   -DSDL_LIBUDEV=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
