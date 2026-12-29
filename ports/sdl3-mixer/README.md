# sdl3-mixer 3.2.6

> Audio mixer library for SDL3 (WAV, FLAC, MP3, Ogg Vorbis, Opus, WavPack, MIDI)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/SDL_mixer.git (tag `release-3.2.6`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`sdl3`](../sdl3/) [`opusfile`](../opusfile/) [`wavpack`](../wavpack/) [`fluidsynth`](../fluidsynth/) |
| Run-time dependencies | [`fluidsynth`](../fluidsynth/) [`opusfile`](../opusfile/) [`sdl3`](../sdl3/) [`wavpack`](../wavpack/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdl3_mixer`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sdl3-mixer` (programs, shared libraries, run-time data) and `sdl3-mixer-dev` (headers, pkg-config/CMake files, static libraries; needs `sdl3-mixer`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sdl3-mixer`](https://openqnx.github.io/oss/package/x86_64/sdl3-mixer.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3-mixer.html)) · [`sdl3-mixer-dev`](https://openqnx.github.io/oss/package/x86_64/sdl3-mixer-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3-mixer-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sdl3-mixer` (dependencies come along); one version: `apk add sdl3-mixer=<version>` | `apk del sdl3-mixer` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sdl3-mixer` (dependencies first) | `oss-get remove sdl3-mixer` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sdl3-mixer-dev` the same way, by its own name (`apk add sdl3-mixer-dev`, `oss-get install sdl3-mixer-dev`, by hand with its own file and list `sdl3-mixer-dev.list`); remove it before `sdl3-mixer`, which it needs.

```sh
# on the QNX target, as root
apk add sdl3-mixer sdl3-mixer-dev
apk add qnx-test-sdl3-mixer && /usr/local/bin/qnx-port-tests/test_sdl3_mixer    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sdl3-mixer sdl3-mixer-dev qnx-test-sdl3-mixer
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sdl3-mixer.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sdl3-mixer.list
rm var/lib/manual/sdl3-mixer.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sdl3-mixer` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (42 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sdl3 opusfile wavpack fluidsynth
```

<details><summary>Full build chain (42)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`flac`](../flac/) [`fluidsynth`](../fluidsynth/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libogg`](../libogg/) [`libsndfile`](../libsndfile/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcursor`](../libxcursor/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxscrnsaver`](../libxscrnsaver/) [`libxtst`](../libxtst/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`opus`](../opus/) [`opusfile`](../opusfile/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sdl3`](../sdl3/) [`sqlite`](../sqlite/) [`wavpack`](../wavpack/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-3.2.6 --recurse-submodules --shallow-submodules \
    https://github.com/libsdl-org/SDL_mixer.git src/sdl3-mixer
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sdl3-mixer -B build/$QNX_ARCH/sdl3-mixer -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DSDLMIXER_TESTS=OFF \
      -DSDLMIXER_EXAMPLES=OFF \
      -DSDLMIXER_VENDORED=OFF \
      -DSDLMIXER_DEPS_SHARED=OFF \
      -DSDLMIXER_STRICT=ON \
      -DSDLMIXER_FLAC=ON \
      -DSDLMIXER_FLAC_DRFLAC=ON \
      -DSDLMIXER_FLAC_LIBFLAC=OFF \
      -DSDLMIXER_MP3=ON \
      -DSDLMIXER_MP3_DRMP3=ON \
      -DSDLMIXER_MP3_MPG123=OFF \
      -DSDLMIXER_VORBIS_STB=ON \
      -DSDLMIXER_VORBIS_VORBISFILE=OFF \
      -DSDLMIXER_VORBIS_TREMOR=OFF \
      -DSDLMIXER_OPUS=ON \
      -DSDLMIXER_WAVPACK=ON \
      -DSDLMIXER_WAVPACK_DSD=OFF \
      -DSDLMIXER_MOD=OFF \
      -DSDLMIXER_GME=OFF \
      -DSDLMIXER_MIDI=ON \
      -DSDLMIXER_MIDI_TIMIDITY=ON \
      -DSDLMIXER_MIDI_FLUIDSYNTH=ON
cmake --build build/$QNX_ARCH/sdl3-mixer -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdl3-mixer
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- SDL3_mixer: audio mixing and decoding for SDL3, the SDL3 counterpart of sdl2-mixer. SDL_mixer 3 is a new API (MIX_Mixer, MIX_Audio, MIX_Track) with its own soname (libSDL3_mixer.so.0) and headers (SDL3_mixer/), so it installs next to sdl2-mixer.
- The decoders chosen as in sdl2-mixer: WAV/AIFF/AU/VOC (built in), FLAC (dr_flac), MP3 (dr_mp3), Ogg Vorbis (stb_vorbis), MIDI (Timidity) -- all bundled with SDL_mixer, no library needed -- plus Opus through the ported opusfile, WavPack through the ported wavpack and FluidSynth (MIDI with a SoundFont the application or SDL_SOUNDFONTS names; Timidity otherwise) through the ported fluidsynth. Linked, not dlopened (SDLMIXER_DEPS_SHARED=OFF: what is loaded at run time is invisible to the package's dependencies); SDLMIXER_STRICT=ON makes a missing one a configure error. The library alternatives for the bundled decoders (libFLAC, mpg123, vorbisfile) are off so the same decoder is used on every build; MOD (libxmp) and game-music-emu are off. Tests and examples are not installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sdl3-mixer`.

### 5. What it installs

23 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libSDL3_mixer.so
/usr/local/lib/libSDL3_mixer.so.0
/usr/local/lib/libSDL3_mixer.so.0.2.6
```

The complete list is `stage/<arch>/.manifest/sdl3-mixer` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sdl3-mixer
ls dists/8.0/*/ | grep '^sdl3-mixer-'
```

This writes `sdl3-mixer-<ver>-r0.tar.gz` (run time) and `sdl3-mixer-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sdl3-mixer
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sdl3-mixer-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sdl3-mixer-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdl3_mixer`](../../tests/src/) links sdl3-mixer the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdl3-mixer`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdl3-mixer
/usr/local/bin/qnx-port-tests/test_sdl3_mixer
```

```
== sdl3-mixer ==
  ok   ...
PASS sdl3-mixer
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdl3_mixer` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdl3_mixer`](../../tests/src/) -- a program linked against sdl3-mixer the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SDL3_mixer version 3.2
   - SDL_Init(0)
   - MIX_Init
   - MIX_CreateMixer: 8000 Hz S16 mono into memory, no device
   - MIX_LoadAudio_IO of the generated WAV
   - duration 4000 frames
   - format 8000 Hz, 1 channel
   - 4000 frames = 500 ms
   - track with the audio
   - MIX_PlayTrack
   - MIX_Generate: 8000 bytes of real audio
   - mixed samples equal the WAV's (+-2)
   - track stopped, stopped callback called once
   - after the end: no real audio, silence
   - track gain 0.5 set and read back
   - gain 0.5 halves every sample (+-2)
   - two tracks of the same audio sum to twice the samples (+-3)
   - MIX_CreateSineWaveAudio 1000 Hz, 0.25, 100 ms
   - 1000 Hz for 100 ms: 200 zero crossings (+-4)
   - peak 0.25 of full scale (+-5 %)
   - libwavpack packed the tone
   - MIX_CreateAudioDecoder on the .wv file
   - WavPack: 8000 Hz mono
   - WavPack decodes to the packed samples (+-1)
   - data that is no audio is refused with an error

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-mixer 3.2.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-mixer-3.2.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-mixer 3.2.6-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-mixer-3.2.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-mixer 3.2.6-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/sdl3-mixer-3.2.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-mixer 3.2.6-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/sdl3-mixer-3.2.6-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.2.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdl3-mixer=<version>`), sources in `ported/sdl3-mixer/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdl3-mixer`; port one with `scripts/port-update sdl3-mixer`.

<details><summary>recipe.sh</summary>

```bash
# SDL3_mixer: audio mixing and decoding for SDL3, the SDL3 counterpart of
# sdl2-mixer. SDL_mixer 3 is a new API (MIX_Mixer, MIX_Audio, MIX_Track)
# with its own soname (libSDL3_mixer.so.0) and headers (SDL3_mixer/), so it
# installs next to sdl2-mixer.
VERSION=3.2.6; GIT=https://github.com/libsdl-org/SDL_mixer.git; REF=release-3.2.6
DEPS="sdl3 opusfile wavpack fluidsynth"
# The decoders chosen as in sdl2-mixer: WAV/AIFF/AU/VOC (built in), FLAC
# (dr_flac), MP3 (dr_mp3), Ogg Vorbis (stb_vorbis), MIDI (Timidity) -- all
# bundled with SDL_mixer, no library needed -- plus Opus through the ported
# opusfile, WavPack through the ported wavpack and FluidSynth (MIDI with a
# SoundFont the application or SDL_SOUNDFONTS names; Timidity otherwise)
# through the ported fluidsynth. Linked, not dlopened
# (SDLMIXER_DEPS_SHARED=OFF: what is loaded at run time is invisible to the
# package's dependencies); SDLMIXER_STRICT=ON makes a missing one a configure
# error. The library alternatives for the bundled decoders (libFLAC, mpg123,
# vorbisfile) are off so the same decoder is used on every build; MOD
# (libxmp) and game-music-emu are off. Tests and examples are not installed.
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DSDLMIXER_TESTS=OFF -DSDLMIXER_EXAMPLES=OFF
                   -DSDLMIXER_VENDORED=OFF -DSDLMIXER_DEPS_SHARED=OFF -DSDLMIXER_STRICT=ON
                   -DSDLMIXER_FLAC=ON -DSDLMIXER_FLAC_DRFLAC=ON -DSDLMIXER_FLAC_LIBFLAC=OFF
                   -DSDLMIXER_MP3=ON -DSDLMIXER_MP3_DRMP3=ON -DSDLMIXER_MP3_MPG123=OFF
                   -DSDLMIXER_VORBIS_STB=ON -DSDLMIXER_VORBIS_VORBISFILE=OFF -DSDLMIXER_VORBIS_TREMOR=OFF
                   -DSDLMIXER_OPUS=ON -DSDLMIXER_WAVPACK=ON -DSDLMIXER_WAVPACK_DSD=OFF
                   -DSDLMIXER_MOD=OFF -DSDLMIXER_GME=OFF
                   -DSDLMIXER_MIDI=ON -DSDLMIXER_MIDI_TIMIDITY=ON -DSDLMIXER_MIDI_FLUIDSYNTH=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
