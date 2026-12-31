# freerdp 3.35.1

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/FreeRDP/FreeRDP.git (tag `3.35.1`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`ffmpeg`](../ffmpeg/) [`jansson`](../jansson/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libx11`](../libx11/) [`libxext`](../libxext/) [`libxkbfile`](../libxkbfile/) [`libxcursor`](../libxcursor/) [`libxinerama`](../libxinerama/) [`libxi`](../libxi/) [`libxrender`](../libxrender/) [`libxrandr`](../libxrandr/) [`libxfixes`](../libxfixes/) |
| Run-time dependencies | [`ffmpeg`](../ffmpeg/) [`icu`](../icu/) [`jansson`](../jansson/) [`libice`](../libice/) [`libsm`](../libsm/) [`libx11`](../libx11/) [`libxcursor`](../libxcursor/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbfile`](../libxkbfile/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`openssl`](../openssl/) [`uriparser`](../uriparser/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_freerdp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `freerdp` (programs, shared libraries, run-time data) and `freerdp-dev` (headers, pkg-config/CMake files, static libraries; needs `freerdp`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`freerdp`](https://openqnx.github.io/oss/package/x86_64/freerdp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/freerdp.html)) · [`freerdp-dev`](https://openqnx.github.io/oss/package/x86_64/freerdp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/freerdp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add freerdp` (dependencies come along); one version: `apk add freerdp=<version>` | `apk del freerdp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install freerdp` (dependencies first) | `oss-get remove freerdp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`freerdp-dev` the same way, by its own name (`apk add freerdp-dev`, `oss-get install freerdp-dev`, by hand with its own file and list `freerdp-dev.list`); remove it before `freerdp`, which it needs.

```sh
# on the QNX target, as root
apk add freerdp freerdp-dev
apk add qnx-test-freerdp && /usr/local/bin/qnx-port-tests/test_freerdp    # its on-target test, from tests-8.0.6-<arch>
apk del freerdp freerdp-dev qnx-test-freerdp
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/freerdp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/freerdp.list
rm var/lib/manual/freerdp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild freerdp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (38 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl zlib ffmpeg jansson libjpeg-turbo libx11 libxext libxkbfile libxcursor libxinerama libxi libxrender libxrandr libxfixes
```

<details><summary>Full build chain (38)</summary>

[`bzip2`](../bzip2/) [`dav1d`](../dav1d/) [`ffmpeg`](../ffmpeg/) [`gettext`](../gettext/) [`jansson`](../jansson/) [`lame`](../lame/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libogg`](../libogg/) [`libtheora`](../libtheora/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libvpx`](../libvpx/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcursor`](../libxcursor/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbfile`](../libxkbfile/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`openh264`](../openh264/) [`openssl`](../openssl/) [`opus`](../opus/) [`pthread-stubs`](../pthread-stubs/) [`x264`](../x264/) [`x265`](../x265/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 3.35.1 --recurse-submodules --shallow-submodules \
    https://github.com/FreeRDP/FreeRDP.git src/freerdp
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/freerdp < ports/freerdp/patches/0001-winpr-qnx.patch
patch -p1 -d src/freerdp < ports/freerdp/patches/0002-simd-flags-qcc.patch
```

**[`0001-winpr-qnx.patch`](patches/0001-winpr-qnx.patch)** — WinPR (FreeRDP's portability layer) on QNX: (1) GetCurrentThreadId() static-asserts that pthread_t is pointer-sized, which QNX's int pthread_t is not -- QNX's pthread_t is already the thread id; (2) the tick counter picks clock_gettime() only when _POSIX_C_SOURCE is defined and otherwise Linux's sysinfo()/<sys/sysinfo.h> -- QNX has clock_gettime(CLOCK_MONOTONIC) and no sysinfo; (3) no CRTSCTS in QNX termios (hardware flow control is IHFLOW | OHFLOW); (4) the System V TCGETA/TCSETA* requests QNX's <sys/ioctl.h> defines use struct termio, which QNX does not declare -- undefine them in the serial port code; (5) the time-zone scan reads dirent d_type, which QNX's struct dirent lacks -- ask lstat() instead.

Touches: `winpr/libwinpr/comm/comm.c`, `winpr/libwinpr/comm/comm_serial_sys.c`, `winpr/libwinpr/sysinfo/sysinfo.c`, `winpr/libwinpr/thread/thread.c`, `winpr/libwinpr/timezone/TimeZoneIanaAbbrevMap.c` · Upstream status: QNX-specific

**[`0002-simd-flags-qcc.patch`](patches/0002-simd-flags-qcc.patch)** — FreeRDP's SIMD detection emits the -msse3/-mssse3/-msse4.1/-mavx2 flags for its x86 codec files only for compilers it lists by CMake id; QNX's qcc (id QCC, a GCC driver that takes the same -m options) was missing, so rfx_sse2.c and friends were compiled without them and failed ('inlining failed ... target specific option mismatch'). List QCC with the GCC-style compilers.

Touches: `cmake/DetectIntrinsicSupport.cmake` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/freerdp -B build/$QNX_ARCH/freerdp -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DWITH_SERVER=OFF \
      -DWITH_SAMPLE=OFF \
      -DWITH_PROXY=OFF \
      -DWITH_SHADOW=OFF \
      -DWITH_KRB5=OFF \
      -DWITH_PCSC=OFF \
      -DWITH_CUPS=OFF \
      -DWITH_PULSE=OFF \
      -DWITH_FUSE=OFF \
      -DCHANNEL_URBDRC=OFF \
      -DWITH_WAYLAND=OFF \
      -DWITH_CLIENT_SDL=OFF \
      -DWITH_XV=OFF \
      -DWITH_MANPAGES=OFF \
      -DWITH_X11=ON \
      -DWITH_FFMPEG=ON \
      -DWITH_SWSCALE=ON \
      -DWITH_JPEG=ON \
      -DWITH_OPENH264=OFF \
      -DWITH_WEBVIEW=OFF \
      -DWITH_SIMD=ON \
      -DWITH_CCACHE=OFF
cmake --build build/$QNX_ARCH/freerdp -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/freerdp
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- freerdp: Remote Desktop Protocol (RDP) client library and the X11 client xfreerdp. Ported by request; see ports/freerdp/README.md.
- OpenSSL (TLS, NTLM, crypto), zlib, FFmpeg (H.264 for the graphics pipeline, audio codecs), jansson (WinPR JSON: Azure AD sign-in), libjpeg; for xfreerdp the X11 libraries with the extensions it uses (keyboard map, cursors, multi-monitor, input, render, randr, fixes).
- The client only: no server, shadow server, proxy or samples (WITH_SERVER and friends). Not on QNX: Kerberos (not ported), PC/SC smart cards, CUPS printing, PulseAudio, FUSE (clipboard file transfer), USB redirection (urbdrc needs libusb hotplug and udev), Wayland and the SDL client (X11 is the desktop here). Xv: no libXv here. Man pages need xsltproc docbook. WITH_CCACHE=OFF: FreeRDP looks for ccache on its own and found the QNX ccache in the staging tree, which cannot run on the build machine.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH freerdp`.

### 5. What it installs

312 files under `/usr/local`: 12 shared-library entries, 3 programs, 277 headers.

```
/usr/local/lib/libfreerdp-client3.so
/usr/local/lib/libfreerdp-client3.so.3
/usr/local/lib/libfreerdp-client3.so.3.35.1
/usr/local/lib/libfreerdp3.so
/usr/local/lib/libfreerdp3.so.3
/usr/local/lib/libfreerdp3.so.3.35.1
/usr/local/lib/libwinpr-tools3.so
/usr/local/lib/libwinpr-tools3.so.3
/usr/local/lib/libwinpr-tools3.so.3.35.1
/usr/local/lib/libwinpr3.so
/usr/local/lib/libwinpr3.so.3
/usr/local/lib/libwinpr3.so.3.35.1
/usr/local/bin/winpr-hash
/usr/local/bin/winpr-makecert
/usr/local/bin/xfreerdp
```

The complete list is `stage/<arch>/.manifest/freerdp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa freerdp
ls dists/8.0/*/ | grep '^freerdp-'
```

This writes `freerdp-<ver>-r0.tar.gz` (run time) and `freerdp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add freerdp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/freerdp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/freerdp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_freerdp`](../../tests/src/) links freerdp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-freerdp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-freerdp
/usr/local/bin/qnx-port-tests/test_freerdp
```

```
== freerdp ==
  ok   ...
PASS freerdp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_freerdp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_freerdp`](../../tests/src/) -- a program linked against freerdp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 3.35.1
   - base64 encode
   - base64 decode
   - SHA-256(abc) = ba7816bf...15ad
   - UTF-8 -> UTF-16: 4 code units, U+00E9
   - UTF-16 -> UTF-8 round trip
   - BGRA32 pixel bytes are B,G,R,A
   - converted to RGBA32
   - format name

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.34.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/freerdp-3.34.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.34.2-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/freerdp-3.34.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/freerdp-3.35.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/freerdp-3.35.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/freerdp-3.35.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/freerdp-3.35.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.34.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/freerdp-3.34.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.34.2-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/freerdp-3.34.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/freerdp-3.35.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/freerdp-3.35.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/freerdp-3.35.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | freerdp 3.35.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/freerdp-3.35.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.35.1**. Kept from earlier: `3.34.1` ([recipe and patches](versions/3.34.1/)), `3.34.2` ([recipe and patches](versions/3.34.2/)), `3.35.0` ([recipe and patches](versions/3.35.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add freerdp=<version>`), sources in `ported/freerdp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates freerdp`; port one with `scripts/port-update freerdp`.

<details><summary>recipe.sh</summary>

```bash
# freerdp: Remote Desktop Protocol (RDP) client library and the X11 client xfreerdp. Ported by request; see ports/freerdp/README.md.
VERSION=3.35.1; GIT=https://github.com/FreeRDP/FreeRDP.git; REF=3.35.1
# OpenSSL (TLS, NTLM, crypto), zlib, FFmpeg (H.264 for the graphics
# pipeline, audio codecs), jansson (WinPR JSON: Azure AD sign-in), libjpeg;
# for xfreerdp the X11 libraries with the extensions it uses (keyboard map,
# cursors, multi-monitor, input, render, randr, fixes).
DEPS="openssl zlib ffmpeg jansson libjpeg-turbo libx11 libxext libxkbfile libxcursor libxinerama libxi libxrender libxrandr libxfixes"
BUILDSYS=cmake
# The client only: no server, shadow server, proxy or samples (WITH_SERVER
# and friends). Not on QNX: Kerberos (not ported), PC/SC smart cards,
# CUPS printing, PulseAudio, FUSE (clipboard file transfer), USB redirection
# (urbdrc needs libusb hotplug and udev), Wayland and the SDL client (X11 is
# the desktop here). Xv: no libXv here. Man pages need xsltproc docbook.
# WITH_CCACHE=OFF: FreeRDP looks for ccache on its own and found the QNX
# ccache in the staging tree, which cannot run on the build machine.
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DWITH_SERVER=OFF -DWITH_SAMPLE=OFF -DWITH_PROXY=OFF -DWITH_SHADOW=OFF
                   -DWITH_KRB5=OFF -DWITH_PCSC=OFF -DWITH_CUPS=OFF -DWITH_PULSE=OFF -DWITH_FUSE=OFF
                   -DCHANNEL_URBDRC=OFF -DWITH_WAYLAND=OFF -DWITH_CLIENT_SDL=OFF -DWITH_XV=OFF
                   -DWITH_MANPAGES=OFF -DWITH_X11=ON -DWITH_FFMPEG=ON -DWITH_SWSCALE=ON -DWITH_JPEG=ON
                   -DWITH_OPENH264=OFF -DWITH_WEBVIEW=OFF -DWITH_SIMD=ON -DWITH_CCACHE=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
