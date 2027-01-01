# mpv 0.42.0

> Command-line media player and libmpv client library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/mpv-player/mpv.git (tag `v0.42.0`) |
| Build system | Meson |
| QNX patches | 5 |
| Build dependencies | [`ffmpeg`](../ffmpeg/) [`libass`](../libass/) [`libplacebo`](../libplacebo/) [`lua5.2`](../lua5.2/) [`zlib`](../zlib/) [`libiconv`](../libiconv/) [`lcms2`](../lcms2/) [`zimg`](../zimg/) [`libjpeg-turbo`](../libjpeg-turbo/) [`curl`](../curl/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`libxkbcommon`](../libxkbcommon/) [`linux-headers-input-codes`](../linux-headers-input-codes/) [`sdl2`](../sdl2/) [`mujs`](../mujs/) [`uchardet`](../uchardet/) [`rubberband`](../rubberband/) [`libsixel`](../libsixel/) [`libbluray`](../libbluray/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libcdio`](../libcdio/) [`libcdio-paranoia`](../libcdio-paranoia/) |
| Run-time dependencies | [`curl`](../curl/) [`ffmpeg`](../ffmpeg/) [`fftw`](../fftw/) [`lcms2`](../lcms2/) [`libass`](../libass/) [`libbluray`](../libbluray/) [`libcdio`](../libcdio/) [`libcdio-paranoia`](../libcdio-paranoia/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libplacebo`](../libplacebo/) [`libsamplerate`](../libsamplerate/) [`libsixel`](../libsixel/) [`libxkbcommon`](../libxkbcommon/) [`lua5.2`](../lua5.2/) [`mujs`](../mujs/) [`rubberband`](../rubberband/) [`sdl2`](../sdl2/) [`uchardet`](../uchardet/) [`wayland`](../wayland/) [`zimg`](../zimg/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mpv`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mpv` (programs, shared libraries, run-time data) and `mpv-dev` (headers, pkg-config/CMake files, static libraries; needs `mpv`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mpv`](https://openqnx.github.io/oss/package/x86_64/mpv.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mpv.html)) · [`mpv-dev`](https://openqnx.github.io/oss/package/x86_64/mpv-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mpv-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mpv` (dependencies come along); one version: `apk add mpv=<version>` | `apk del mpv` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mpv` (dependencies first) | `oss-get remove mpv` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mpv-dev` the same way, by its own name (`apk add mpv-dev`, `oss-get install mpv-dev`, by hand with its own file and list `mpv-dev.list`); remove it before `mpv`, which it needs.

```sh
# on the QNX target, as root
apk add mpv mpv-dev
apk add qnx-test-mpv && /usr/local/bin/qnx-port-tests/test_mpv    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mpv mpv-dev qnx-test-mpv
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mpv.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mpv.list
rm var/lib/manual/mpv.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mpv` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (67 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild ffmpeg libass libplacebo lua5.2 zlib libiconv lcms2 zimg libjpeg-turbo curl wayland wayland-protocols libxkbcommon linux-headers-input-codes sdl2 mujs uchardet rubberband libsixel libbluray libdvdnav libdvdread libcdio libcdio-paranoia
```

<details><summary>Full build chain (67)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`dav1d`](../dav1d/) [`expat`](../expat/) [`ffmpeg`](../ffmpeg/) [`fftw`](../fftw/) [`flac`](../flac/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`lame`](../lame/) [`lcms2`](../lcms2/) [`libass`](../libass/) [`libbluray`](../libbluray/) [`libcdio`](../libcdio/) [`libcdio-paranoia`](../libcdio-paranoia/) [`libdvdnav`](../libdvdnav/) [`libdvdread`](../libdvdread/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libplacebo`](../libplacebo/) [`libpng`](../libpng/) [`libsamplerate`](../libsamplerate/) [`libsixel`](../libsixel/) [`libsndfile`](../libsndfile/) [`libtheora`](../libtheora/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`linux-headers-input-codes`](../linux-headers-input-codes/) [`lua5.2`](../lua5.2/) [`mpg123`](../mpg123/) [`mujs`](../mujs/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`rubberband`](../rubberband/) [`sdl2`](../sdl2/) [`sqlite`](../sqlite/) [`uchardet`](../uchardet/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`x264`](../x264/) [`x265`](../x265/) [`xz`](../xz/) [`zimg`](../zimg/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.42.0 --recurse-submodules --shallow-submodules \
    https://github.com/mpv-player/mpv.git src/mpv
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mpv < ports/mpv/patches/0001-qnx-no-sa-restart.patch
patch -p1 -d src/mpv < ports/mpv/patches/0002-qnx-libregex.patch
patch -p1 -d src/mpv < ports/mpv/patches/0003-qnx-wlshm-shm-anon.patch
patch -p1 -d src/mpv < ports/mpv/patches/0004-qnx-alsa-iec958-rates.patch
patch -p1 -d src/mpv < ports/mpv/patches/0005-qnx-locale-check-decimal-point.patch
```

**[`0001-qnx-no-sa-restart.patch`](patches/0001-qnx-no-sa-restart.patch)** — osdep, input: define SA_RESTART where the system has none (QNX)

> QNX's <signal.h> has SA_RESTART commented out ("not supported yet"), so
> the terminal, subprocess and IPC code does not compile:
> "'SA_RESTART' undeclared". Define it to 0 where the header has none: the
> handlers are installed without it, as on any system where a kernel call
> interrupted by a handled signal returns EINTR.
>
> Two of the three places only ignore SIGPIPE (nothing is interrupted by an
> ignored signal). The terminal code handles SIGCONT, SIGTSTP, SIGTTIN,
> SIGTTOU and SIGWINCH; its input loop goes round again after a poll() that
> returns early and takes EINTR from read() as "try again". What is lost is
> the restart of a call in another thread that one of these terminal
> signals happens to interrupt, which QNX cannot provide.

Touches: `osdep/terminal-unix.c`, `osdep/subprocess-posix.c`, `input/ipc-unix.c` · Upstream status: QNX-specific

**[`0002-qnx-libregex.patch`](patches/0002-qnx-libregex.patch)** — meson: link libregex on QNX

> QNX keeps the POSIX regex functions (regcomp, regexec, regerror, regfree)
> in libregex, not in libc; sub/filter_regex.c (the --sub-filter-regex
> subtitle filter, built on every POSIX system) then fails to link with
> "undefined reference to `regcomp'". Link libregex on QNX.

Touches: `meson.build` · Upstream status: QNX-specific

**[`0003-qnx-wlshm-shm-anon.patch`](patches/0003-qnx-wlshm-shm-anon.patch)** — wayland: wl_shm buffers from shm_open(SHM_ANON) where there is no memfd_create()

> vo_wayland_allocate_memfd() -- the buffer memory of the wlshm video output
> (software rendering into wl_shm buffers) -- exists only with
> memfd_create(), so on a system without it vo_wlshm.c is not built at all
> and "--vo=wlshm" is unknown. QNX has no memfd_create(); its
> shm_open(SHM_ANON, ...) creates the same kind of object, an unnamed shared
> memory object that lives as long as a descriptor or mapping of it does and
> can be passed to the compositor.
>
> A new feature, shm-anon (wayland, no memfd_create(), <sys/mman.h> defines
> SHM_ANON), builds vo_wlshm.c and gives vo_wayland_allocate_memfd() a
> second implementation: shm_open(SHM_ANON), close-on-exec, sized with
> ftruncate(). There are no seals to set; the compositor maps what it is
> given, as with any wl_shm client that does not seal. dmabuf-wayland keeps
> requiring memfd_create().

Touches: `meson.build`, `video/out/vo.c`, `video/out/wayland_common.c` · Upstream status: QNX-specific

**[`0004-qnx-alsa-iec958-rates.patch`](patches/0004-qnx-alsa-iec958-rates.patch)** — ao_alsa: define the IEC958 sample rate codes QNX's header lacks

> <alsa/asoundef.h> of QNX SDP 8.0 defines IEC958_AES3_CON_FS_ only for
> 44.1, 48 and 32 kHz. Define the missing codes (values of IEC 60958-3, as
> in alsa-lib) when the header does not.

Touches: `audio/out/ao_alsa.c` · Upstream status: QNX-specific

**[`0005-qnx-locale-check-decimal-point.patch`](patches/0005-qnx-locale-check-decimal-point.patch)** — player: check the decimal point, not the locale's name, on QNX

> mpv refuses to start unless setlocale(LC_NUMERIC, NULL) is "C" or
> "C.UTF-8". On QNX the name is neither, in a program that never changed
> its locale as well, so every invocation printed "Non-C locale detected.
> This is not supported." and ended (seen on the target: --version, --help
> and playback all failed). Ask localeconv() for the decimal point, which is
> what the check is about.

Touches: `player/main.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mpv; B=build/$QNX_ARCH/mpv; mkdir -p $B
```

```bash
do_patch() { rm -rf "$SRCROOT/.git"; }
```

```bash
do_configure() {
  qnx_sdp_pc || return 1
  local v
  v=$(sed -n 's/^#define[ \t]*SND_LIB_VERSION_STR[ \t]*"\(.*\)".*/\1/p' "${QNX_TARGET_SDP:-$QNX_TARGET}/usr/include/alsa/version.h")
  [ -n "$v" ] || { echo "no SND_LIB_VERSION_STR in the SDP's <alsa/version.h>"; return 1; }
  printf 'Name: alsa\nDescription: QNX SDP libasound (ALSA-compatible API, io-snd)\nVersion: %s\nLibs: -lasound\n' "$v" > "$QNX_SDP_PC_DIR/alsa.pc"
  qnx_meson_setup
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mpv: a command-line media player (and libmpv, its client library) on FFmpeg, libass and libplacebo -- the usual formats, subtitles, Lua scripts and the on-screen controller, a JSON IPC socket. Video outputs built: gpu, gpu-next  OpenGL ES through EGL on a Wayland surface (labwc): the SDP's libEGL with its Wayland platform, as GTK 4 and the compositor itself use it; wlshm          software rendering into wl_shm buffers -- any Wayland compositor, no GL (patches/0003: QNX has no memfd_create(), the buffers come from shm_open(SHM_ANON)); sdl            SDL2, whose QNX driver draws on QNX Screen directly, with or without a compositor running (mpv picks it by itself when there is no Wayland display); sixel          SIXEL graphics in a terminal (libsixel); null, image, tct, kitty, libmpv (always built). Audio outputs: alsa, on the SDP's libasound (an ALSA-compatible API, playing through io-snd), plus null and pcm (a WAV file).
- The on-screen display, the controller and subtitles without embedded fonts are drawn by libass with a font fontconfig finds.
- What is on, beyond the outputs above: - lua=lua5.2: the scripts that come with mpv (on-screen controller, stats, console, auto profiles, ytdl hook) and the user's. mpv takes Lua 5.1, 5.2 or LuaJIT; named, so that "auto" cannot pick another one staged. - libcurl: mpv's own http/https stream reader. FFmpeg is built here without a TLS library, so this is what plays https:// URLs. - iconv (subtitle character sets), zlib, lcms2 (ICC profiles), zimg (the high quality software scaler), jpeg (screenshots), libavdevice (the av:// input, lavfi sources). - cplugins (C plugins loaded with dlopen()) stays on "auto": built when the linker takes -rdynamic. - javascript: user scripts in JavaScript (*.js) through MuJS, next to Lua. - uchardet: the character set of subtitle files without a declared encoding is detected (needs iconv, which is on). - rubberband: the "rubberband" audio filter (pitch-correct speed change and pitch shifting of higher quality than the built-in scaletempo2). - sixel: the "sixel" video output draws in a terminal that understands SIXEL graphics (next to tct and kitty). - libbluray (bd://, bluray://), dvdnav (dvd://, menus through libdvdnav) and dvda (DVD-Audio through libdvdread): discs are read from an image file or a directory tree given with --bluray-device / --dvd-device; encrypted discs are not handled (no libaacs, no libdvdcss). - cdda (cdda://): audio CD extraction through libcdio-paranoia. libcdio has no QNX drive driver, so the source is an image (--cdda-device with a CUE/BIN, NRG or TOC file), not a drive. What is off, and why: - Linux kernel interfaces QNX does not have: drm/gbm/egl-drm (KMS), vaapi, vdpau, dmabuf-wayland (dma-buf hardware frames), dvbin (DVB tuners), oss-audio. - sound servers that are not on QNX: pipewire, pulse, jack, sndio; openal and sdl2-audio are left out because alsa already reaches io-snd. - x11 and everything on it (xv, gl-x11, egl-x11, the X11 clipboard): the desktop is Wayland; X clients would go through Xwayland for no gain. - vulkan: libplacebo is built with its OpenGL renderer only. shaderc/spirv-cross belong to the Direct3D 11 output. - libarchive: stream/stream_libarchive.c needs locale_t, newlocale() and uselocale(), which QNX's C library does not have (its <locale.h> has no locale_t; only the C++ library carries one internally). - not ported here: vapoursynth, subrandr. libcaca is ported but stays off (tct, kitty and sixel already draw in a terminal). - no man page (rst2man is not a build tool here; "mpv --help", "--list-options" and "--h=<pattern>" are the built-in reference), no HTML/PDF manual. - build-date=false: no time stamp in the binary (reproducible packages). b_asneeded=false: mpv is C and has no need of libgcc_s itself, so with --as-needed the linker drops it (the cross file's -shared-libgcc) and then takes the long double helpers that a shared library of the link wants (__mulxc3 / __multf3) from libgcc.a, where they are hidden: "hidden symbol ... is referenced by DSO".
- The version string comes from "git describe --dirty", which says "v0.42.0-dirty" for a checkout with the QNX patches applied; without a .git directory common/meson.build falls back to the release number.
- EGL and libasound are SDP libraries without pkg-config files, and mpv asks for "egl" and "alsa" by pkg-config: egl.pc from scripts/lib/sdp-pc.sh, and an alsa.pc next to it (sdl2.pc also names alsa in Requires.private). The version is the one the SDP's <alsa/version.h> states.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mpv`.

### 5. What it installs

28 files under `/usr/local`: 3 shared-library entries, 1 programs, 5 headers.

```
/usr/local/lib/libmpv.so
/usr/local/lib/libmpv.so.2
/usr/local/lib/libmpv.so.2.6.0
/usr/local/bin/mpv
```

The complete list is `stage/<arch>/.manifest/mpv` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mpv
ls dists/8.0/*/ | grep '^mpv-'
```

This writes `mpv-<ver>-r0.tar.gz` (run time) and `mpv-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mpv
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mpv-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mpv-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mpv`](../../tests/src/) links mpv the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mpv`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mpv
/usr/local/bin/qnx-port-tests/test_mpv
```

```
== mpv ==
  ok   ...
PASS mpv
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mpv` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mpv`](../../tests/src/) -- a program linked against mpv the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: mpv v0.42.0
   - runs on libplacebo v7.387.0
   - $(echo
   - --help prints the usage text
   - --list-options: … lines
   - video output: …
   - audio output: …
   - protocols: file:// and https://
   - ffmpeg made the clip (… bytes)
   - --vo=null --ao=null: played to the end, exit 0
   - a file that is not there: exit 2
   - --vo=image --frames=3: 3 PNG files
   - each frame: PNG signature, IHDR 160x120
   - --ao=pcm: a RIFF/WAVE file
   - the WAV file holds the two seconds (… bytes)
   - Lua script: …
   - labwc up (headless)
   - --vo=wlshm: …
   - --vo=wlshm: 20 frames into wl_shm buffers, exit 0

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r0 | ❌ FAIL | 2026-12-10 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r1 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/mpv-0.42.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mpv-0.42.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/mpv-0.42.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r0 | ❌ FAIL | 2026-12-10 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r1 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/mpv-0.42.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mpv-0.42.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mpv 0.42.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/mpv-0.42.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.42.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mpv=<version>`), sources in `ported/mpv/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mpv`; port one with `scripts/port-update mpv`.

<details><summary>recipe.sh</summary>

```bash
# mpv: a command-line media player (and libmpv, its client library) on
# FFmpeg, libass and libplacebo -- the usual formats, subtitles, Lua
# scripts and the on-screen controller, a JSON IPC socket.
# Video outputs built:
#   gpu, gpu-next  OpenGL ES through EGL on a Wayland surface (labwc): the
#                  SDP's libEGL with its Wayland platform, as GTK 4 and the
#                  compositor itself use it;
#   wlshm          software rendering into wl_shm buffers -- any Wayland
#                  compositor, no GL (patches/0003: QNX has no
#                  memfd_create(), the buffers come from shm_open(SHM_ANON));
#   sdl            SDL2, whose QNX driver draws on QNX Screen directly, with
#                  or without a compositor running (mpv picks it by itself
#                  when there is no Wayland display);
#   sixel          SIXEL graphics in a terminal (libsixel);
#   null, image, tct, kitty, libmpv (always built).
# Audio outputs: alsa, on the SDP's libasound (an ALSA-compatible API,
# playing through io-snd), plus null and pcm (a WAV file).
VERSION=0.42.0; GIT=https://github.com/mpv-player/mpv.git; REF=v0.42.0
DEPS="ffmpeg libass libplacebo lua5.2 zlib libiconv lcms2 zimg libjpeg-turbo curl
      wayland wayland-protocols libxkbcommon linux-headers-input-codes sdl2
      mujs uchardet rubberband libsixel libbluray libdvdnav libdvdread libcdio libcdio-paranoia"
# The on-screen display, the controller and subtitles without embedded
# fonts are drawn by libass with a font fontconfig finds.
RUNTIME_DEPS="font-dejavu"
BUILDSYS=meson
# What is on, beyond the outputs above:
# - lua=lua5.2: the scripts that come with mpv (on-screen controller, stats,
#   console, auto profiles, ytdl hook) and the user's. mpv takes Lua 5.1,
#   5.2 or LuaJIT; named, so that "auto" cannot pick another one staged.
# - libcurl: mpv's own http/https stream reader. FFmpeg is built here
#   without a TLS library, so this is what plays https:// URLs.
# - iconv (subtitle character sets), zlib, lcms2 (ICC profiles), zimg (the
#   high quality software scaler), jpeg (screenshots), libavdevice (the
#   av:// input, lavfi sources).
# - cplugins (C plugins loaded with dlopen()) stays on "auto": built when
#   the linker takes -rdynamic.
# - javascript: user scripts in JavaScript (*.js) through MuJS, next to Lua.
# - uchardet: the character set of subtitle files without a declared
#   encoding is detected (needs iconv, which is on).
# - rubberband: the "rubberband" audio filter (pitch-correct speed change
#   and pitch shifting of higher quality than the built-in scaletempo2).
# - sixel: the "sixel" video output draws in a terminal that understands
#   SIXEL graphics (next to tct and kitty).
# - libbluray (bd://, bluray://), dvdnav (dvd://, menus through
#   libdvdnav) and dvda (DVD-Audio through libdvdread): discs are read from
#   an image file or a directory tree given with --bluray-device /
#   --dvd-device; encrypted discs are not handled (no libaacs, no
#   libdvdcss).
# - cdda (cdda://): audio CD extraction through libcdio-paranoia. libcdio
#   has no QNX drive driver, so the source is an image (--cdda-device with a
#   CUE/BIN, NRG or TOC file), not a drive.
# What is off, and why:
# - Linux kernel interfaces QNX does not have: drm/gbm/egl-drm (KMS),
#   vaapi, vdpau, dmabuf-wayland (dma-buf hardware frames), dvbin (DVB
#   tuners), oss-audio.
# - sound servers that are not on QNX: pipewire, pulse, jack, sndio;
#   openal and sdl2-audio are left out because alsa already reaches io-snd.
# - x11 and everything on it (xv, gl-x11, egl-x11, the X11 clipboard): the
#   desktop is Wayland; X clients would go through Xwayland for no gain.
# - vulkan: libplacebo is built with its OpenGL renderer only.
#   shaderc/spirv-cross belong to the Direct3D 11 output.
# - libarchive: stream/stream_libarchive.c needs locale_t, newlocale() and
#   uselocale(), which QNX's C library does not have (its <locale.h> has no
#   locale_t; only the C++ library carries one internally).
# - not ported here: vapoursynth, subrandr. libcaca is ported but stays
#   off (tct, kitty and sixel already draw in a terminal).
# - no man page (rst2man is not a build tool here; "mpv --help",
#   "--list-options" and "--h=<pattern>" are the built-in reference), no
#   HTML/PDF manual.
# - build-date=false: no time stamp in the binary (reproducible packages).
# b_asneeded=false: mpv is C and has no need of libgcc_s itself, so with --as-needed the linker
# drops it (the cross file's -shared-libgcc) and then takes the long double helpers that a shared
# library of the link wants (__mulxc3 / __multf3) from libgcc.a, where they are hidden:
# "hidden symbol ... is referenced by DSO".
MESON_ARGS_EXTRA=( -Db_asneeded=false -Dcplayer=true -Dlibmpv=true -Dbuild-date=false -Dtests=false
  -Dlua=lua5.2 -Dlibcurl=enabled -Diconv=enabled -Dzlib=enabled -Dlcms2=enabled
  -Dzimg=enabled -Djpeg=enabled -Dlibavdevice=enabled
  -Dwayland=enabled -Degl=enabled -Degl-wayland=enabled -Dgl=enabled -Dplain-gl=enabled
  -Dsdl2-video=enabled -Dsdl2-audio=disabled -Dsdl2-gamepad=disabled
  -Dalsa=enabled
  -Ddrm=disabled -Dgbm=disabled -Degl-drm=disabled -Ddmabuf-wayland=disabled
  -Dvaapi=disabled -Dvdpau=disabled -Dcuda-hwaccel=disabled -Dcuda-interop=disabled
  -Ddvbin=disabled -Doss-audio=disabled
  -Dpipewire=disabled -Dpulse=disabled -Djack=disabled -Dsndio=disabled -Dopenal=disabled
  -Dx11=disabled -Dxv=disabled -Dgl-x11=disabled -Degl-x11=disabled -Dx11-clipboard=disabled
  -Dvulkan=disabled -Dshaderc=disabled -Dspirv-cross=disabled
  -Djavascript=enabled -Duchardet=enabled -Drubberband=enabled -Dsixel=enabled
  -Dlibbluray=enabled -Ddvdnav=enabled -Ddvda=enabled -Dcdda=enabled
  -Dlibarchive=disabled -Dvapoursynth=disabled -Dsubrandr=disabled -Dcaca=disabled
  -Dmanpage-build=disabled -Dhtml-build=disabled -Dpdf-build=disabled )
# The version string comes from "git describe --dirty", which says
# "v0.42.0-dirty" for a checkout with the QNX patches applied; without a
# .git directory common/meson.build falls back to the release number.
do_patch() { rm -rf "$SRCROOT/.git"; }
# EGL and libasound are SDP libraries without pkg-config files, and mpv asks
# for "egl" and "alsa" by pkg-config: egl.pc from scripts/lib/sdp-pc.sh, and
# an alsa.pc next to it (sdl2.pc also names alsa in Requires.private). The
# version is the one the SDP's <alsa/version.h> states.
source "$WS/scripts/lib/sdp-pc.sh"
do_configure() {
  qnx_sdp_pc || return 1
  local v
  v=$(sed -n 's/^#define[ \t]*SND_LIB_VERSION_STR[ \t]*"\(.*\)".*/\1/p' "${QNX_TARGET_SDP:-$QNX_TARGET}/usr/include/alsa/version.h")
  [ -n "$v" ] || { echo "no SND_LIB_VERSION_STR in the SDP's <alsa/version.h>"; return 1; }
  printf 'Name: alsa\nDescription: QNX SDP libasound (ALSA-compatible API, io-snd)\nVersion: %s\nLibs: -lasound\n' "$v" > "$QNX_SDP_PC_DIR/alsa.pc"
  qnx_meson_setup
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
