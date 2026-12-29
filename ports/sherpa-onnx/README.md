# sherpa-onnx 2.0.4

> Offline speech recognition, synthesis and speaker tools on ONNX Runtime

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/k2-fsa/sherpa-onnx.git (tag `v2.0.4`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`onnxruntime`](../onnxruntime/) |
| Run-time dependencies | [`onnxruntime`](../onnxruntime/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sherpa_onnx`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sherpa-onnx` (programs, shared libraries, run-time data) and `sherpa-onnx-dev` (headers, pkg-config/CMake files, static libraries; needs `sherpa-onnx`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sherpa-onnx`](https://openqnx.github.io/oss/package/x86_64/sherpa-onnx.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sherpa-onnx.html)) · [`sherpa-onnx-dev`](https://openqnx.github.io/oss/package/x86_64/sherpa-onnx-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sherpa-onnx-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sherpa-onnx` (dependencies come along); one version: `apk add sherpa-onnx=<version>` | `apk del sherpa-onnx` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sherpa-onnx` (dependencies first) | `oss-get remove sherpa-onnx` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sherpa-onnx-dev` the same way, by its own name (`apk add sherpa-onnx-dev`, `oss-get install sherpa-onnx-dev`, by hand with its own file and list `sherpa-onnx-dev.list`); remove it before `sherpa-onnx`, which it needs.

```sh
# on the QNX target, as root
apk add sherpa-onnx sherpa-onnx-dev
apk add qnx-test-sherpa-onnx && /usr/local/bin/qnx-port-tests/test_sherpa_onnx    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sherpa-onnx sherpa-onnx-dev qnx-test-sherpa-onnx
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sherpa-onnx.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sherpa-onnx.list
rm var/lib/manual/sherpa-onnx.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sherpa-onnx` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild onnxruntime
```

<details><summary>Full build chain (4)</summary>

[`abseil`](../abseil/) [`onnxruntime`](../onnxruntime/) [`protobuf`](../protobuf/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.0.4 --recurse-submodules --shallow-submodules \
    https://github.com/k2-fsa/sherpa-onnx.git src/sherpa-onnx
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sherpa-onnx < ports/sherpa-onnx/patches/0001-option-not-to-install-onnxruntime.patch
patch -p1 -d src/sherpa-onnx < ports/sherpa-onnx/patches/0002-setvbuf-instead-of-setlinebuf.patch
```

**[`0001-option-not-to-install-onnxruntime.patch`](patches/0001-option-not-to-install-onnxruntime.patch)** — Option to not install a copy of the pre-installed onnxruntime

> With a pre-installed onnxruntime (SHERPA_ONNXRUNTIME_LIB_DIR) the install
> step copies every libonnxruntime* file of that directory into its own lib
> directory. As a packaged component next to an onnxruntime package this
> ships the same libraries (the same sonames) a second time. The new option
> SHERPA_ONNX_INSTALL_ONNXRUNTIME (ON by default: unchanged behaviour) turns
> the copy off.

Touches: `cmake/onnxruntime.cmake`, `CMakeLists.txt` · Upstream status: Pending

**[`0002-setvbuf-instead-of-setlinebuf.patch`](patches/0002-setvbuf-instead-of-setlinebuf.patch)** — Set stderr line-buffered with setvbuf instead of setlinebuf

> setlinebuf() is a BSD/GNU extension that QNX's C library does not have
> ("'setlinebuf' was not declared in this scope"). setvbuf() with _IOLBF is
> the standard C call for the same thing.

Touches: `sherpa-onnx/csrc/parse-options.h` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/sherpa-onnx; B=build/$QNX_ARCH/sherpa-onnx; mkdir -p $B
```

```bash
do_patch() {
  local name url sum tb
  mkdir -p "$WS/dist"
  echo "$SHERPA_ARCHIVES" | while read -r name url sum; do
    [ -n "$name" ] || continue
    tb="$WS/dist/sherpa-onnx-dep-$name"
    [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$url" || exit 1
    echo "$sum  $tb" | sha256sum -c --status || { echo "checksum mismatch: $tb"; rm -f "$tb"; exit 1; }
    cp "$tb" "$SRCROOT/$name" || exit 1
  done
}
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  if [ -f "$STAGE$PREFIX/sherpa-onnx.pc" ]; then
    install -d "$STAGE$PREFIX/lib/pkgconfig" && mv "$STAGE$PREFIX/sherpa-onnx.pc" "$STAGE$PREFIX/lib/pkgconfig/sherpa-onnx.pc"
  fi
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sherpa-onnx: speech processing on ONNX Runtime, without a network connection -- streaming and non-streaming speech recognition, text to speech, voice activity detection, keyword spotting, speaker identification and diarization, audio tagging, punctuation, speech enhancement. The C API (libsherpa-onnx-c-api), the C++ API (libsherpa-onnx-cxx-api) and the command line programs (sherpa-onnx, sherpa-onnx-offline, sherpa-onnx-offline-tts, sherpa-onnx-vad, sherpa-onnx-keyword-spotter, ...). The models are not part of this component: they are ONNX files from the project's model releases. ONNX Runtime is the installed component. The other libraries the build needs are small and specific to it: upstream's CMake files name one archive of each, with its SHA256, and compile it into the libraries (static, hidden symbols). They are fetched here, with the source, into the places those CMake files look first, so that configuring needs no network: kaldi-native-fbank, kaldi_native_io, kaldifst, kaldi-decoder, kaldi-hmm-gmm, simple-sentencepiece, OpenFst (the fork kaldifst is written for)                                        Apache-2.0 kissfft BSD-3-Clause, hclust-cpp BSD-2-Clause, Eigen MPL-2.0, utf8proc MIT, nlohmann/json MIT Not built: the microphone programs (upstream builds its own PortAudio for them, or uses ALSA), the WebSocket server and client, the Python module.
- name-in-the-source-tree  URL  SHA256 (the ones cmake/<name>.cmake pins)
- Where the build looks for the installed ONNX Runtime (cmake/onnxruntime.cmake).
- CMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE: the static helper libraries are linked whole into the shared ones with $<LINK_LIBRARY:WHOLE_ARCHIVE,...>. CMake defines that feature per platform and compiler and has no entry for the QNX compiler driver ("Feature 'WHOLE_ARCHIVE' ... is not supported"); it is given here in the GNU ld form CMake uses on Linux.
- sherpa-onnx.pc is installed into the prefix itself: put it where pkg-config looks.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sherpa-onnx`.

### 5. What it installs

32 files under `/usr/local`: 2 shared-library entries, 27 programs, 2 headers.

```
/usr/local/lib/libsherpa-onnx-c-api.so
/usr/local/lib/libsherpa-onnx-cxx-api.so
/usr/local/bin/sherpa-onnx
/usr/local/bin/sherpa-onnx-alsa
/usr/local/bin/sherpa-onnx-alsa-offline
/usr/local/bin/sherpa-onnx-alsa-offline-audio-tagging
/usr/local/bin/sherpa-onnx-alsa-offline-speaker-identification
/usr/local/bin/sherpa-onnx-fa
/usr/local/bin/sherpa-onnx-keyword-spotter
/usr/local/bin/sherpa-onnx-keyword-spotter-alsa
/usr/local/bin/sherpa-onnx-offline
/usr/local/bin/sherpa-onnx-offline-audio-tagging
/usr/local/bin/sherpa-onnx-offline-denoiser
/usr/local/bin/sherpa-onnx-offline-diacritization
/usr/local/bin/sherpa-onnx-offline-language-identification
/usr/local/bin/sherpa-onnx-offline-parallel
...
```

The complete list is `stage/<arch>/.manifest/sherpa-onnx` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sherpa-onnx
ls dists/8.0/*/ | grep '^sherpa-onnx-'
```

This writes `sherpa-onnx-<ver>-r0.tar.gz` (run time) and `sherpa-onnx-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sherpa-onnx
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sherpa-onnx-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sherpa-onnx-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sherpa_onnx`](../../tests/src/) links sherpa-onnx the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sherpa-onnx`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sherpa-onnx
/usr/local/bin/qnx-port-tests/test_sherpa_onnx
```

```
== sherpa-onnx ==
  ok   ...
PASS sherpa-onnx
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sherpa_onnx` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sherpa_onnx`](../../tests/src/) -- a program linked against sherpa-onnx the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 2.0.4
   - it runs on the installed ONNX Runtime (same version string)
   - SherpaOnnxFileExists: a file that exists, one that does not
   - a mono 16-bit WAVE file of 6 samples is 56 bytes
   - the header: RIFF/WAVE, PCM, 1 channel, 16000 Hz, 32000 bytes/s, 16 bits, 12 data bytes
   - the samples: 0, 16383, -16383, 32767, -32767, and 2.0 clamped to 32767; nothing written past the end
   - the buffer reads back: 16000 Hz, 6 samples, each value / 32768
   - the same through a file at 22050 Hz
   - a file that is not a WAVE file: NULL
   - a file that does not exist: NULL
   - a resampler from 16000 Hz to 8000 Hz
   - 1 s of input gives 1 s of output (8000 samples, within 10)
   - the 440 Hz tone is still a 440 Hz tone
   - with its amplitude of 0.5
   - after a reset: 0.1 s in, 0.1 s out
   - a buffer of capacity 8 holds 6 pushed samples, head 0
   - after popping 4: size 2, head 4
   - 5 more samples wrap around: samples 4..10 of the timeline are 5..11
   - a slice from the middle: index 8, 2 samples
   - reset: empty, head 0
   - a manager for embeddings of dimension 4, empty
   - three speakers added (one from a list of two embeddings)
   - a name that is already there is refused
   - contains bob, not dave
   - the nearest speaker to (0.1, 0.9, 0.05, 0) above 0.5 is bob
   - ... and 13 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sherpa-onnx 2.0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/sherpa-onnx-2.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sherpa-onnx 2.0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/sherpa-onnx-2.0.4-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sherpa-onnx=<version>`), sources in `ported/sherpa-onnx/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sherpa-onnx`; port one with `scripts/port-update sherpa-onnx`.

<details><summary>recipe.sh</summary>

```bash
# sherpa-onnx: speech processing on ONNX Runtime, without a network
# connection -- streaming and non-streaming speech recognition, text to
# speech, voice activity detection, keyword spotting, speaker identification
# and diarization, audio tagging, punctuation, speech enhancement. The C API
# (libsherpa-onnx-c-api), the C++ API (libsherpa-onnx-cxx-api) and the
# command line programs (sherpa-onnx, sherpa-onnx-offline,
# sherpa-onnx-offline-tts, sherpa-onnx-vad, sherpa-onnx-keyword-spotter,
# ...). The models are not part of this component: they are ONNX files from
# the project's model releases.
# ONNX Runtime is the installed component. The other libraries the build
# needs are small and specific to it: upstream's CMake files name one
# archive of each, with its SHA256, and compile it into the libraries
# (static, hidden symbols). They are fetched here, with the source, into
# the places those CMake files look first, so that configuring needs no
# network:
#   kaldi-native-fbank, kaldi_native_io, kaldifst, kaldi-decoder,
#   kaldi-hmm-gmm, simple-sentencepiece, OpenFst (the fork kaldifst is
#   written for)                                        Apache-2.0
#   kissfft BSD-3-Clause, hclust-cpp BSD-2-Clause, Eigen MPL-2.0,
#   utf8proc MIT, nlohmann/json MIT
# Not built: the microphone programs (upstream builds its own PortAudio for
# them, or uses ALSA), the WebSocket server and client, the Python module.
VERSION=2.0.4; GIT=https://github.com/k2-fsa/sherpa-onnx.git; REF=v2.0.4
DEPS="onnxruntime"
# name-in-the-source-tree  URL  SHA256 (the ones cmake/<name>.cmake pins)
SHERPA_ARCHIVES="
kaldi-native-fbank-1.23.3.tar.gz https://github.com/csukuangfj/kaldi-native-fbank/archive/refs/tags/v1.23.3.tar.gz 1f14b426da8701b6e14acf6c72e7517f42710d7239dc2868e6610b8fc46ae4b0
kaldi_native_io-1.23.2.tar.gz https://github.com/csukuangfj/kaldi_native_io/archive/refs/tags/v1.23.2.tar.gz 8c0eadd3aa2d9cafe62e82c2e3075a57bc41cac7e83f9553671413f07b070426
kissfft-febd4caeed32e33ad8b2e0bb5ea77542c40f18ec.zip https://github.com/mborgerding/kissfft/archive/febd4caeed32e33ad8b2e0bb5ea77542c40f18ec.zip 497103e664168ebe39580b757adbe616f6cf85a16572af581ca7bc42d0ab13fd
openfst-1.8.5-2026-11-21.tar.gz https://github.com/csukuangfj/openfst/archive/refs/tags/v1.8.5-2026-11-21.tar.gz 9ea090fd9b17cf4edfbc47ab49f0645d1b70eb48cd21047c1897509c379a9ef1
utf8proc-2.12.0.tar.gz https://github.com/JuliaStrings/utf8proc/archive/refs/tags/v2.12.0.tar.gz f564011d38b2888d583d510b08e69ffa15aa117155db1b9b49ef1dfe1fa25111
kaldifst-1.9.2.tar.gz https://github.com/k2-fsa/kaldifst/archive/refs/tags/v1.9.2.tar.gz 8007cfde794f6c5e287d0e5e22753c1cf3503c9b02512fbcd6dc5d75e5b41fa2
kaldi-decoder-0.6.5.tar.gz https://github.com/k2-fsa/kaldi-decoder/archive/refs/tags/v0.6.5.tar.gz 05ff4b0350eb6e18f670d0c78903b3c5dab436e4321dffd90ef14f26ea6d7c85
kaldi-hmm-gmm-1.4.0.tar.gz https://github.com/csukuangfj/kaldi-hmm-gmm/archive/refs/tags/v1.4.0.tar.gz 8bf0e2e13fe9f2a8d24ac6cc8ec74baba2e7d97dbe75da6b2733b0733b02d59b
simple-sentencepiece-0.7.tar.gz https://github.com/pkufool/simple-sentencepiece/archive/refs/tags/v0.7.tar.gz 1748a822060a35baa9f6609f84efc8eb54dc0e74b9ece3d82367b7119fdc75af
json-3.12.0.tar.gz https://github.com/nlohmann/json/archive/refs/tags/v3.12.0.tar.gz 4b92eb0c06d10683f7447ce9406cb97cd4b453be18d7279320f7b2f025c10187
hclust-cpp-2026-02-25.tar.gz https://github.com/csukuangfj/hclust-cpp/archive/refs/tags/2026-02-25.tar.gz 8f14e024c709d73afb40ae69cb22de4b73dba67cbce40f2e518813da8139ab56
eigen-5.0.1.tar.gz https://gitlab.com/libeigen/eigen/-/archive/5.0.1/eigen-5.0.1.tar.gz e9c326dc8c05cd1e044c71f30f1b2e34a6161a3b6ecf445d56b53ff1669e3dec
"
do_patch() {
  local name url sum tb
  mkdir -p "$WS/dist"
  echo "$SHERPA_ARCHIVES" | while read -r name url sum; do
    [ -n "$name" ] || continue
    tb="$WS/dist/sherpa-onnx-dep-$name"
    [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$url" || exit 1
    echo "$sum  $tb" | sha256sum -c --status || { echo "checksum mismatch: $tb"; rm -f "$tb"; exit 1; }
    cp "$tb" "$SRCROOT/$name" || exit 1
  done
}
# Where the build looks for the installed ONNX Runtime (cmake/onnxruntime.cmake).
export SHERPA_ONNXRUNTIME_INCLUDE_DIR="$STAGE$PREFIX/include/onnxruntime"
export SHERPA_ONNXRUNTIME_LIB_DIR="$STAGE$PREFIX/lib"
# CMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE: the static helper libraries are
# linked whole into the shared ones with $<LINK_LIBRARY:WHOLE_ARCHIVE,...>.
# CMake defines that feature per platform and compiler and has no entry for
# the QNX compiler driver ("Feature 'WHOLE_ARCHIVE' ... is not supported");
# it is given here in the GNU ld form CMake uses on Linux.
CMAKE_ARGS_EXTRA=(
  "-DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE=LINKER:--whole-archive;<LINK_ITEM>;LINKER:--no-whole-archive"
  -DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE_SUPPORTED=TRUE
  -DBUILD_SHARED_LIBS=ON
  -DSHERPA_ONNX_USE_PRE_INSTALLED_ONNXRUNTIME_IF_AVAILABLE=ON
  # patches/0001: the onnxruntime component installs these libraries.
  -DSHERPA_ONNX_INSTALL_ONNXRUNTIME=OFF
  -DSHERPA_ONNX_ENABLE_C_API=ON -DSHERPA_ONNX_ENABLE_BINARY=ON
  -DSHERPA_ONNX_ENABLE_TTS=ON -DSHERPA_ONNX_ENABLE_SPEAKER_DIARIZATION=ON
  -DSHERPA_ONNX_ENABLE_PORTAUDIO=OFF -DSHERPA_ONNX_ENABLE_WEBSOCKET=OFF
  -DSHERPA_ONNX_ENABLE_PYTHON=OFF -DSHERPA_ONNX_ENABLE_TESTS=OFF
  -DSHERPA_ONNX_BUILD_C_API_EXAMPLES=OFF -DSHERPA_ONNX_ENABLE_GPU=OFF
)
# sherpa-onnx.pc is installed into the prefix itself: put it where
# pkg-config looks.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  if [ -f "$STAGE$PREFIX/sherpa-onnx.pc" ]; then
    install -d "$STAGE$PREFIX/lib/pkgconfig" && mv "$STAGE$PREFIX/sherpa-onnx.pc" "$STAGE$PREFIX/lib/pkgconfig/sherpa-onnx.pc"
  fi
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
