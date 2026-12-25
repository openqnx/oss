# sdl2-compat 2.32.76

> SDL2 compatibility layer implemented on top of SDL3

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/sdl2-compat.git (tag `release-2.32.76`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`sdl3`](../sdl3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdl2_compat`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sdl2-compat` (programs, shared libraries, run-time data) and `sdl2-compat-dev` (headers, pkg-config/CMake files, static libraries; needs `sdl2-compat`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sdl2-compat`](https://openqnx.github.io/oss/package/x86_64/sdl2-compat.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl2-compat.html)) · [`sdl2-compat-dev`](https://openqnx.github.io/oss/package/x86_64/sdl2-compat-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl2-compat-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sdl2-compat` (dependencies come along); one version: `apk add sdl2-compat=<version>` | `apk del sdl2-compat` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sdl2-compat` (dependencies first) | `oss-get remove sdl2-compat` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sdl2-compat-dev` the same way, by its own name (`apk add sdl2-compat-dev`, `oss-get install sdl2-compat-dev`, by hand with its own file and list `sdl2-compat-dev.list`); remove it before `sdl2-compat`, which it needs.

```sh
# on the QNX target, as root
apk add sdl2-compat sdl2-compat-dev
apk add qnx-test-sdl2-compat && /usr/local/bin/qnx-port-tests/test_sdl2_compat    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sdl2-compat sdl2-compat-dev qnx-test-sdl2-compat
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sdl2-compat.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sdl2-compat.list
rm var/lib/manual/sdl2-compat.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sdl2-compat` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (34 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sdl3
```

<details><summary>Full build chain (34)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcursor`](../libxcursor/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxscrnsaver`](../libxscrnsaver/) [`libxtst`](../libxtst/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sdl3`](../sdl3/) [`sqlite`](../sqlite/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-2.32.76 --recurse-submodules --shallow-submodules \
    https://github.com/libsdl-org/sdl2-compat.git src/sdl2-compat
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sdl2-compat -B build/$QNX_ARCH/sdl2-compat -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DSDL2COMPAT_TESTS=OFF \
      -DSDL2COMPAT_INSTALL_TESTS=OFF
cmake --build build/$QNX_ARCH/sdl2-compat -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdl2-compat
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sdl2-compat: the SDL2 API implemented on top of SDL3 (the image's SDL2). Installs libSDL2-2.0 like the sdl2 component, so use one or the other.
- libSDL2 here loads libSDL3.so.0 with dlopen() at run time (it has no DT_NEEDED on it), so the package dependency on sdl3 has to be stated.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sdl2-compat`.

### 5. What it installs

112 files under `/usr/local`: 4 shared-library entries, 1 programs, 92 headers.

```
/usr/local/lib/libSDL2-2.0.so
/usr/local/lib/libSDL2-2.0.so.0
/usr/local/lib/libSDL2-2.0.so.0.3200.76
/usr/local/lib/libSDL2.so
/usr/local/bin/sdl2-config
```

The complete list is `stage/<arch>/.manifest/sdl2-compat` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sdl2-compat
ls dists/8.0/*/ | grep '^sdl2-compat-'
```

This writes `sdl2-compat-<ver>-r0.tar.gz` (run time) and `sdl2-compat-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sdl2-compat
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sdl2-compat-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sdl2-compat-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdl2_compat`](../../tests/src/) links sdl2-compat the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdl2-compat`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdl2-compat
/usr/local/bin/qnx-port-tests/test_sdl2_compat
```

```
== sdl2-compat ==
  ok   ...
PASS sdl2-compat
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdl2_compat` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdl2_compat`](../../tests/src/) -- a program linked against sdl2-compat the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - dlopen libSDL2-2.0.so.0
   - all SDL2 entry points resolve
   - sdl2-compat loaded libSDL3.so.0
   - SDL2 API version 2.32.76
   - scratch directory
   - SDL_Init(VIDEO|AUDIO|EVENTS|TIMER)
   - video driver is dummy (SDL_VIDEODRIVER honoured)
   - audio driver is disk (SDL_AUDIODRIVER honoured)
   - 64x48 ARGB8888 surface
   - SDL_FillRect: blue background
   - SDL_CreateSoftwareRenderer
   - SDL_RenderFillRect: green square
   - SDL_RenderReadPixels
   - background pixel is blue
   - SDL_FillRect square is red
   - renderer square is green
   - SDL_CreateWindow on the dummy driver
   - window is 160x120
   - window surface 160x120
   - SDL_UpdateWindowSurface
   - SDL_OpenAudioDevice (callback, 44.1 kHz S16 stereo)
   - obtained spec as requested
   - the callback was pulled (>= 4 buffers)
   - the disk driver wrote the audio
   - written samples are exactly the callback's

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl2-compat 2.32.60-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/sdl2-compat-2.32.60-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sdl2-compat 2.32.60-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/sdl2-compat-2.32.60-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.60-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-compat-2.32.60-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.74-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-compat-2.32.74-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.74-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-compat-2.32.74-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.76-r0 | ✅ PASS | 2026-12-20 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-compat-2.32.76-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.76-r1 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-compat-2.32.76-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.76-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/sdl2-compat-2.32.76-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl2-compat 2.32.60-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/sdl2-compat-2.32.60-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sdl2-compat 2.32.60-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/sdl2-compat-2.32.60-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.60-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/sdl2-compat-2.32.60-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.74-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/sdl2-compat-2.32.74-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.74-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/sdl2-compat-2.32.74-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.76-r0 | ✅ PASS | 2026-12-20 | [log](../../tests/logs/8.0.6/x86_64/sdl2-compat-2.32.76-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.76-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/sdl2-compat-2.32.76-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl2-compat 2.32.76-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/sdl2-compat-2.32.76-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.32.76**. Kept from earlier: `2.32.60` ([recipe and patches](versions/2.32.60/)), `2.32.74` ([recipe and patches](versions/2.32.74/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdl2-compat=<version>`), sources in `ported/sdl2-compat/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdl2-compat`; port one with `scripts/port-update sdl2-compat`.

<details><summary>recipe.sh</summary>

```bash
# sdl2-compat: the SDL2 API implemented on top of SDL3 (the image's SDL2).
# Installs libSDL2-2.0 like the sdl2 component, so use one or the other.
VERSION=2.32.76; GIT=https://github.com/libsdl-org/sdl2-compat.git; REF=release-2.32.76
DEPS="sdl3"
# libSDL2 here loads libSDL3.so.0 with dlopen() at run time (it has no
# DT_NEEDED on it), so the package dependency on sdl3 has to be stated.
RUNTIME_DEPS="sdl3"
CONFLICTS="sdl2"
CMAKE_ARGS_EXTRA=( -DSDL2COMPAT_TESTS=OFF -DSDL2COMPAT_INSTALL_TESTS=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
