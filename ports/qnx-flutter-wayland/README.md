# qnx-flutter-wayland 0.3

> A small Flutter embedder for QNX: Flutter apps in a Wayland window (software rendering; OpenGL ES on request)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`flutter-engine`](../flutter-engine/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`libxkbcommon`](../libxkbcommon/) |
| Run-time dependencies | [`flutter-engine`](../flutter-engine/) [`libxkbcommon`](../libxkbcommon/) [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_qnx_flutter_wayland`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `qnx-flutter-wayland`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`qnx-flutter-wayland`](https://openqnx.github.io/oss/package/x86_64/qnx-flutter-wayland.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qnx-flutter-wayland.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add qnx-flutter-wayland` (dependencies come along); one version: `apk add qnx-flutter-wayland=<version>` | `apk del qnx-flutter-wayland` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install qnx-flutter-wayland` (dependencies first) | `oss-get remove qnx-flutter-wayland` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-qnx-flutter-wayland && /usr/local/bin/qnx-port-tests/test_qnx_flutter_wayland    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del qnx-flutter-wayland qnx-test-qnx-flutter-wayland
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/qnx-flutter-wayland.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/qnx-flutter-wayland.list
rm var/lib/manual/qnx-flutter-wayland.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild qnx-flutter-wayland` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (20 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild flutter-engine wayland wayland-protocols libxkbcommon
```

<details><summary>Full build chain (20)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`flutter-engine`](../flutter-engine/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-flutter-wayland/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/qnx-flutter-wayland; B=build/$QNX_ARCH/qnx-flutter-wayland; mkdir -p $B
```

```bash
do_build() {
  local X="$STAGE$PREFIX/share/wayland-protocols/stable/xdg-shell/xdg-shell.xml" V="$S/virtual-keyboard-unstable-v1.xml"
  local L=(-L"$STAGE$PREFIX/lib" -Wl,-rpath-link,"$STAGE$PREFIX/lib" -Wl,--disable-new-dtags -Wl,-rpath,"$PREFIX/lib")
  mkdir -p "$B" && cd "$B" && \
  "$_wls" client-header "$X" xdg-shell-client-protocol.h && \
  "$_wls" private-code "$X" xdg-shell-protocol.c && \
  "$_wls" client-header "$V" virtual-keyboard-unstable-v1-client-protocol.h && \
  "$_wls" private-code "$V" virtual-keyboard-unstable-v1-protocol.c && \
  qcc -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I. -I"$S" -I"$STAGE$PREFIX/include" \
      -DICU_DATA_DEFAULT="\"$PREFIX/share/flutter/icudtl.dat\"" \
      -o qnx-flutter-wayland "$S/qnx_flutter_wayland.c" xdg-shell-protocol.c \
      "${L[@]}" -lwayland-client -lxkbcommon -lflutter_engine && \
  qcc -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I. -I"$STAGE$PREFIX/include" \
      -o wl-type "$S/qnx_wl_type.c" virtual-keyboard-unstable-v1-protocol.c \
      "${L[@]}" -lwayland-client -lxkbcommon
}
```

```bash
do_install() {
  install -Dm755 "$B/qnx-flutter-wayland" "$STAGE$PREFIX/bin/qnx-flutter-wayland" && \
  install -Dm755 "$B/wl-type" "$STAGE$PREFIX/libexec/qnx-flutter-wayland/wl-type"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qnx-flutter-wayland: a small Flutter embedder for QNX on Wayland (labwc). Written for this tree (files/qnx_flutter_wayland.c, C): an xdg-shell window on wl_shm buffers that the engine's software renderer draws into; its own platform task runner (poll on the Wayland fd, a wake pipe and the next task's time). Input: mouse (pointer, wheel) and keyboard. Keys are handled as Flutter's Linux (GTK) embedder handles them: libxkbcommon reads the compositor's keymap; every key goes to the app as a Flutter key event (physical and logical key from Flutter's GTK key tables, in files/flutter_key_mapping.h) and as a "flutter/keyevent" message in GTK's form; key repeat at the compositor's rate. Text input: the "flutter/textinput" channel (setClient, setEditingState, clearClient, ...); a key the app does not handle types its character into the text field (Home/End, Enter as in GTK). No input method (IME) or compose keys. Scale: the device pixel ratio is the surface's preferred buffer scale, else the largest scale of the outputs the window is on (integer scales, QNX_FLUTTER_SCALE=<n> sets one); a window resized by the compositor gets new buffers and window metrics. QNX_FLUTTER_FPS=<s> prints the frame rate, QNX_FLUTTER_DEBUG_INPUT=1 logs input and text editing. Renderer: --renderer auto|gl|sw (QNX_FLUTTER_RENDERER). auto (the default) and sw = the engine's software renderer: with GL read back through the CPU, software was the faster of the two on the GPU boards measured, so GL is used only when asked for. gl = OpenGL ES (Impeller by default, Skia GL with --no-impeller / QNX_FLUTTER_IMPELLER=0) into an offscreen framebuffer, read back into the same wl_shm buffers (rows flipped, BGRA when GL_EXT_read_format_bgra, else RGBA swapped on the copy). With GLES 3 the read-back is asynchronous: the engine draws into two framebuffers in turn (it asks for one each frame); after a frame a fence, and a reader thread (its own context in the share group) waits for it, reads that framebuffer's colour renderbuffer with glReadPixels and copies the frame out while the engine draws the next one; frames stay in order and the last frame of an app that stops drawing is still shown. (Reading into pixel pack buffers instead did not help: Mesa's V3D driver does that read inside glReadPixels.) GLES 2, QNX_FLUTTER_GL_READ=sync or a failed fence = one framebuffer read on the raster thread. A BGRA read refused as a format turns to RGBA; any other read error skips that frame only. A framebuffer that is not complete is made again with new renderbuffers; if that fails as well, the app restarts with the software renderer (one log line). EGL on Screen's default display, a GLES 3 (else 2) context for the raster thread and shared ones for the IO thread and the reader, no window surface (surfaceless, else 1x1 pbuffers). libEGL.so.1 and libGLESv2.so.1 are dlopen'ed, never linked (no new DT_NEEDED, no new RUNTIME_DEPS: they are the OS's), so the same binary starts without GL; --renderer gl then ends at once (rc 1) saying why. QNX's libEGL exit()s the process when Screen is not running (no /dev/screen/.config): that case is caught before any EGL call, and GL is first set up in a forked child so that a failing driver cannot end the app (QNX_FLUTTER_GL_PROBE=0 skips that). QNX_FLUTTER_GL_SELFTEST=<s>: a known frame drawn with GL goes through the same framebuffer, read-back and copy; its pixels are checked in the wl_shm buffer and glReadPixels (and the asynchronous read-back) is timed (no engine frame: works with any engine). QNX_FLUTTER_GL_FAULT=fbo:<n> or fbo-once:<n> breaks the framebuffer from or at frame n (on-target test). qnx-flutter-wayland [--size WxH] [--title T] [--app-id ID] [--renderer R] [--impeller|--no-impeller] <bundle dir> (flutter_assets/, libapp.so[, icudtl.dat]); --size sets the starting window size $PREFIX/libexec/qnx-flutter-wayland/wl-type (files/qnx_wl_type.c) types text and keys into the focused window through a virtual keyboard (zwp_virtual_keyboard_v1; the protocol file is wlroots' copy, in files/): the on-target test uses it. QNX's loader does not expand $ORIGIN in RPATH/RUNPATH, so the program names $PREFIX/lib as its RPATH (DT_RPATH) to find libflutter_engine.so and libwayland-client. The loader uses it for the program's own NEEDED only, not for those libraries' (libffi of libwayland-client): outside a desktop session (whose LD_LIBRARY_PATH has $PREFIX/lib) an app's launcher sets LD_LIBRARY_PATH, as flutter-counter does.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH qnx-flutter-wayland`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/qnx-flutter-wayland
```

The complete list is `stage/<arch>/.manifest/qnx-flutter-wayland` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa qnx-flutter-wayland
ls dists/8.0/*/ | grep '^qnx-flutter-wayland-'
```

This writes `qnx-flutter-wayland-<ver>-r0.tar.gz` (run time) and `qnx-flutter-wayland-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add qnx-flutter-wayland
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/qnx-flutter-wayland-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/qnx-flutter-wayland-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_qnx_flutter_wayland`](../../tests/src/) links qnx-flutter-wayland the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-qnx-flutter-wayland`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-qnx-flutter-wayland
/usr/local/bin/qnx-port-tests/test_qnx_flutter_wayland
```

```
== qnx-flutter-wayland ==
  ok   ...
PASS qnx-flutter-wayland
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_qnx_flutter_wayland` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_qnx_flutter_wayland`](../../tests/src/) -- a program linked against qnx-flutter-wayland the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --help: usage with the bundle layout
   - --help names --size, --title and --app-id
   - --help names keyboard input and QNX_FLUTTER_SCALE
   - --help names --renderer, --impeller/--no-impeller and QNX_FLUTTER_RENDERER
   - --renderer vulkan is refused (rc 2)
   - QNX_FLUTTER_IMPELLER=yes is refused (rc 2)
   - wl-type helper installed (--help)
   - QNX_FLUTTER_SCALE=9 is refused (rc 2)
   - a window size out of range is refused (rc 2)
   - a missing bundle (or no display) is refused (rc …)
   - labwc up (headless)
   - the app runs: $(grep -m 1
   - still running 5 s later (frames on the headless output)
   - renderer auto: the software renderer, GL not tried
   - the window has the keyboard focus
   - key a: down, physical 0x70004 (KeyA), logical 0x61, char a
   - key a: up
   - Tab: physical 0x7002b, logical 0x100000009
   - the app answered all … key messages (key event and flutter/keyevent)
   - Shift+b: logical 0x62, char B
   - a key held 1.5 s repeats (… repeat events)
   - SIGTERM: clean exit (rc 0) after … s
   - --renderer gl: runs with OpenGL ES (…)
   - --renderer gl without GL: rc 1 in … s, …
   - GL read-back with Mesa (…): 4 known pixels right, top row first
   - ... and 9 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r0 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/qnx-flutter-wayland-0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/qnx-flutter-wayland-0.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r2 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/qnx-flutter-wayland-0.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r3 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/qnx-flutter-wayland-0.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.2-r0 | ❌ FAIL | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/qnx-flutter-wayland-0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.3-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/qnx-flutter-wayland-0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r0 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r2 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r3 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.1-r4 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.1-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.2-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.3-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-flutter-wayland 0.3-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/qnx-flutter-wayland-0.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.3**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add qnx-flutter-wayland=<version>`), sources in `ported/qnx-flutter-wayland/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates qnx-flutter-wayland`; port one with `scripts/port-update qnx-flutter-wayland`.

<details><summary>recipe.sh</summary>

```bash
# qnx-flutter-wayland: a small Flutter embedder for QNX on Wayland (labwc).
# Written for this tree (files/qnx_flutter_wayland.c, C): an xdg-shell window
# on wl_shm buffers that the engine's software renderer draws into; its own
# platform task runner (poll on the Wayland fd, a wake pipe and the next
# task's time). Input: mouse (pointer, wheel) and keyboard. Keys are handled
# as Flutter's Linux (GTK) embedder handles them: libxkbcommon reads the
# compositor's keymap; every key goes to the app as a Flutter key event
# (physical and logical key from Flutter's GTK key tables, in
# files/flutter_key_mapping.h) and as a "flutter/keyevent" message in GTK's
# form; key repeat at the compositor's rate. Text input: the
# "flutter/textinput" channel (setClient, setEditingState, clearClient, ...);
# a key the app does not handle types its character into the text field
# (Home/End, Enter as in GTK). No input method (IME) or compose keys.
# Scale: the device pixel ratio is the surface's preferred buffer scale, else
# the largest scale of the outputs the window is on (integer scales,
# QNX_FLUTTER_SCALE=<n> sets one); a window resized by the compositor gets
# new buffers and window metrics. QNX_FLUTTER_FPS=<s> prints the frame rate,
# QNX_FLUTTER_DEBUG_INPUT=1 logs input and text editing.
# Renderer: --renderer auto|gl|sw (QNX_FLUTTER_RENDERER). auto (the
# default) and sw = the engine's software renderer: with GL read back through
# the CPU, software was the faster of the two on the GPU boards measured, so
# GL is used only when asked for. gl = OpenGL ES (Impeller by default, Skia GL
# with --no-impeller / QNX_FLUTTER_IMPELLER=0) into an offscreen framebuffer,
# read back into the same wl_shm buffers (rows flipped, BGRA when
# GL_EXT_read_format_bgra, else RGBA swapped on the copy). With GLES 3 the
# read-back is asynchronous: the engine draws into two framebuffers in turn
# (it asks for one each frame); after a frame a fence, and a reader thread
# (its own context in the share group) waits for it, reads that framebuffer's
# colour renderbuffer with glReadPixels and copies the frame out while the
# engine draws the next one; frames stay in order and the last frame of an app
# that stops drawing is still shown. (Reading into pixel pack buffers instead
# did not help: Mesa's V3D driver does that read inside glReadPixels.) GLES 2,
# QNX_FLUTTER_GL_READ=sync or a failed fence = one framebuffer read on the
# raster thread. A BGRA read refused as a format turns to RGBA; any other read
# error skips that frame only. A framebuffer that is not complete is made
# again with new renderbuffers; if that fails as well, the app restarts with
# the software renderer (one log line). EGL on Screen's default display, a GLES 3 (else 2)
# context for the raster thread and shared ones for the IO thread and the
# reader, no window surface (surfaceless, else 1x1 pbuffers). libEGL.so.1 and
# libGLESv2.so.1 are dlopen'ed, never linked (no new DT_NEEDED, no new
# RUNTIME_DEPS: they are the OS's), so the same binary starts without GL;
# --renderer gl then ends at once (rc 1) saying why. QNX's libEGL exit()s the
# process when Screen is not running (no /dev/screen/.config): that case is
# caught before any EGL call, and GL is first set up in a forked child so that
# a failing driver cannot end the app (QNX_FLUTTER_GL_PROBE=0 skips that).
# QNX_FLUTTER_GL_SELFTEST=<s>: a known frame drawn with GL goes through the
# same framebuffer, read-back and copy; its pixels are checked in the wl_shm
# buffer and glReadPixels (and the asynchronous read-back) is timed (no
# engine frame: works with any engine). QNX_FLUTTER_GL_FAULT=fbo:<n> or
# fbo-once:<n> breaks the framebuffer from or at frame n (on-target test).
#
#   qnx-flutter-wayland [--size WxH] [--title T] [--app-id ID] [--renderer R]
#     [--impeller|--no-impeller] <bundle dir>
#     (flutter_assets/, libapp.so[, icudtl.dat]); --size sets the starting window size
#
# $PREFIX/libexec/qnx-flutter-wayland/wl-type (files/qnx_wl_type.c) types
# text and keys into the focused window through a virtual keyboard
# (zwp_virtual_keyboard_v1; the protocol file is wlroots' copy, in files/):
# the on-target test uses it.
#
# QNX's loader does not expand $ORIGIN in RPATH/RUNPATH, so the program names
# $PREFIX/lib as its RPATH (DT_RPATH) to find libflutter_engine.so and
# libwayland-client. The loader uses it for the program's own NEEDED only, not
# for those libraries' (libffi of libwayland-client): outside a desktop session
# (whose LD_LIBRARY_PATH has $PREFIX/lib) an app's launcher sets
# LD_LIBRARY_PATH, as flutter-counter does.
VERSION=0.3
DEPS="flutter-engine wayland wayland-protocols libxkbcommon"
RUNTIME_DEPS="flutter-engine wayland libxkbcommon"
BUILDSYS=custom
_wls="$WS/hosttools/bin/wayland-scanner"; [ -x "$_wls" ] || _wls=$(command -v wayland-scanner)
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/qnx-flutter-wayland/files/." "$SRCROOT/"; }
do_build() {
  local X="$STAGE$PREFIX/share/wayland-protocols/stable/xdg-shell/xdg-shell.xml" V="$S/virtual-keyboard-unstable-v1.xml"
  local L=(-L"$STAGE$PREFIX/lib" -Wl,-rpath-link,"$STAGE$PREFIX/lib" -Wl,--disable-new-dtags -Wl,-rpath,"$PREFIX/lib")
  mkdir -p "$B" && cd "$B" && \
  "$_wls" client-header "$X" xdg-shell-client-protocol.h && \
  "$_wls" private-code "$X" xdg-shell-protocol.c && \
  "$_wls" client-header "$V" virtual-keyboard-unstable-v1-client-protocol.h && \
  "$_wls" private-code "$V" virtual-keyboard-unstable-v1-protocol.c && \
  qcc -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I. -I"$S" -I"$STAGE$PREFIX/include" \
      -DICU_DATA_DEFAULT="\"$PREFIX/share/flutter/icudtl.dat\"" \
      -o qnx-flutter-wayland "$S/qnx_flutter_wayland.c" xdg-shell-protocol.c \
      "${L[@]}" -lwayland-client -lxkbcommon -lflutter_engine && \
  qcc -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -I. -I"$STAGE$PREFIX/include" \
      -o wl-type "$S/qnx_wl_type.c" virtual-keyboard-unstable-v1-protocol.c \
      "${L[@]}" -lwayland-client -lxkbcommon
}
do_install() {
  install -Dm755 "$B/qnx-flutter-wayland" "$STAGE$PREFIX/bin/qnx-flutter-wayland" && \
  install -Dm755 "$B/wl-type" "$STAGE$PREFIX/libexec/qnx-flutter-wayland/wl-type"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
