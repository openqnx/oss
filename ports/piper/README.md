# piper 1.9.3

> Piper neural text to speech: libpiper (C API) and the piper_exe program, on ONNX Runtime and espeak-ng

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/OHF-Voice/piper1-gpl.git (tag `v1.9.3`) |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | [`espeak-ng`](../espeak-ng/) [`onnxruntime`](../onnxruntime/) |
| Run-time dependencies | [`espeak-ng`](../espeak-ng/) [`onnxruntime`](../onnxruntime/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_piper`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `piper` (programs, shared libraries, run-time data) and `piper-dev` (headers, pkg-config/CMake files, static libraries; needs `piper`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`piper`](https://openqnx.github.io/oss/package/x86_64/piper.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/piper.html)) · [`piper-dev`](https://openqnx.github.io/oss/package/x86_64/piper-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/piper-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add piper` (dependencies come along); one version: `apk add piper=<version>` | `apk del piper` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install piper` (dependencies first) | `oss-get remove piper` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`piper-dev` the same way, by its own name (`apk add piper-dev`, `oss-get install piper-dev`, by hand with its own file and list `piper-dev.list`); remove it before `piper`, which it needs.

```sh
# on the QNX target, as root
apk add piper piper-dev
apk add qnx-test-piper && /usr/local/bin/qnx-port-tests/test_piper    # its on-target test, from tests-8.0.6-<arch>-p
apk del piper piper-dev qnx-test-piper
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/piper.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/piper.list
rm var/lib/manual/piper.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild piper` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (5 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild espeak-ng onnxruntime
```

<details><summary>Full build chain (5)</summary>

[`abseil`](../abseil/) [`espeak-ng`](../espeak-ng/) [`onnxruntime`](../onnxruntime/) [`protobuf`](../protobuf/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.9.3 --recurse-submodules --shallow-submodules \
    https://github.com/OHF-Voice/piper1-gpl.git src/piper
```

The project lives in the `libpiper/` subdirectory of the repository.

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/piper < ports/piper/patches/0001-system-espeak-ng.patch
patch -p1 -d src/piper < ports/piper/patches/0002-optional-japanese-frontend.patch
patch -p1 -d src/piper < ports/piper/patches/0003-qnx-major-minor-macros.patch
patch -p1 -d src/piper < ports/piper/patches/0004-config-missing-returns-null.patch
```

**[`0001-system-espeak-ng.patch`](patches/0001-system-espeak-ng.patch)** — Option to use the installed espeak-ng instead of building a private copy.

> libpiper's build downloads espeak-ng with git, builds a private static
> copy for the build machine's compiler and installs a second
> share/espeak-ng-data. In a cross build that espeak-ng could not compile
> its own data, and the workspace has espeak-ng as a component of its own.
> PIPER_USE_SYSTEM_ESPEAK_NG=ON takes the installed one through pkg-config
> (its shared library, nothing installed twice).
>
> The program looked for espeak-ng-data next to its executable, found
> through /proc/self/exe -- which QNX does not have (std::filesystem::
> canonical() threw before any option was looked at). With the installed
> espeak-ng there is nothing next to the executable: unless --espeak_data
> is given, no path is passed and espeak-ng uses its own data directory.
> Off by default, upstream's behaviour is unchanged.
>
> As of 1.9.0 upstream finds the executable through /proc/self/exefile on
> QNX, but espeak-ng-data next to it is still the private copy this option
> leaves out, so the program keeps passing no path. The OpenJTalk frontend
> (new in 1.9.0) is linked the same way in both branches.

Touches: `libpiper/CMakeLists.txt`, `libpiper/src/main/main.cpp` · Upstream status: QNX-specific

**[`0002-optional-japanese-frontend.patch`](patches/0002-optional-japanese-frontend.patch)** — Option to build libpiper without the Japanese (OpenJTalk) frontend.

> 1.9.0 phonemizes Japanese voices with OpenJTalk: CMake fetches
> tsukumijima/open_jtalk with git during the build (ExternalProject) and
> compiles it with the build machine's compiler -- no toolchain file is
> passed on -- into a static library that libpiper links. In a cross build
> for QNX that library is for Linux and the link fails; the fetched source
> would also not be part of the component's published source.
> PIPER_WITH_JAPANESE=OFF leaves open_jtalk out and compiles
> src/japanese_phonemizer_none.cpp instead: its load() always fails, so
> piper_create() refuses a Japanese voice exactly as it does when the
> dictionary is missing (which a QNX target does not have either: ~107 MB,
> downloaded on demand by the Python package). Every other voice is
> unaffected. On by default, upstream's behaviour is unchanged.

Touches: `libpiper/CMakeLists.txt`, `libpiper/src/japanese_phonemizer_none.cpp` · Upstream status: QNX-specific

**[`0003-qnx-major-minor-macros.patch`](patches/0003-qnx-major-minor-macros.patch)** — Keep QNX's major()/minor() macros away from uni-algo's version class.

> QNX's <sys/types.h> defines major(device) and minor(device) as function-
> like macros. The bundled uni-algo header has member functions of those
> names in its version class, which the preprocessor rewrote into syntax
> errors ("expected unqualified-id before 'int'"). The macros are removed
> before the class; nothing in libpiper uses device numbers.

Touches: `libpiper/include/uni_algo.h` · Upstream status: QNX-specific

**[`0004-config-missing-returns-null.patch`](patches/0004-config-missing-returns-null.patch)** — piper_create() is a C entry point: a missing or unreadable voice configuration made json::parse throw through it and the caller aborted. Return NULL as for the other load failures.

Touches: `libpiper/src/piper.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/piper/libpiper; B=build/$QNX_ARCH/piper; mkdir -p $B
```

```bash
do_build() { cmake --build "$B" -j4; }
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -Dm644 "$SRCROOT/COPYING" "$STAGE$PREFIX/share/licenses/piper/COPYING"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- piper: Piper, a fast local neural text to speech system (VITS voices run with ONNX Runtime, text turned into phonemes by espeak-ng). This is the maintained upstream, OHF-Voice/piper1-gpl (GPL-3.0-or-later): rhasspy/piper and rhasspy/piper-phonemize, the earlier C++ program and its phonemizer library, are archived, and their successor is no longer split in two -- libpiper does the phonemizing itself, with espeak-ng's own API. Built from its libpiper/ directory: libpiper.so with the C API of piper.h (piper_create(), piper_synthesize_start()/_next(): text in, float samples out) and piper_exe, the command line program (text on stdin, WAV files or raw samples out). The Python package (training, HTTP server) is not built. A voice is two files, <voice>.onnx and <voice>.onnx.json; none is part of this component (ports/piper-voice-en-us-joe is one). What is different here, and why: - espeak-ng is the espeak-ng component, not a private static copy that the build downloads and compiles (patches/0001, PIPER_USE_SYSTEM_ESPEAK_NG): one library and one share/espeak-ng-data on the target. piper_exe then needs no --espeak_data; upstream finds the data through /proc/self/exe, which QNX does not have. libpiper needs espeak_TextToPhonemesWithTerminator(), newer than espeak-ng 1.52.0: ports/espeak-ng backports it. - ONNX Runtime is the onnxruntime component through its CMake package, not the 1.22 binary release upstream downloads -- there is none for QNX. (1.9.0 reads the output names with calls 1.20 has, so the replacement patch of earlier versions is gone.) - No Japanese voices (patches/0002, PIPER_WITH_JAPANESE=OFF): 1.9.0 fetches OpenJTalk with git during the build and compiles it for the build machine. A Japanese voice is refused at piper_create(), as without its dictionary. - patches/0003: QNX's major()/minor() macros against a bundled header.
- onnxruntime_DIR: find_package(onnxruntime) must find the staged package; if it did not, the build would download a Linux binary.
- -j4: other builds share the machine.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH piper`.

### 5. What it installs

4 files under `/usr/local`: 1 shared-library entries, 1 programs, 1 headers.

```
/usr/local/lib/libpiper.so
/usr/local/bin/piper_exe
```

The complete list is `stage/<arch>/.manifest/piper` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa piper
ls dists/8.0/*/ | grep '^piper-'
```

This writes `piper-<ver>-r0.tar.gz` (run time) and `piper-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add piper
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/piper-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/piper-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_piper`](../../tests/src/) links piper the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-piper`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-piper
/usr/local/bin/qnx-port-tests/test_piper
```

```
== piper ==
  ok   ...
PASS piper
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_piper` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_piper`](../../tests/src/) -- a program linked against piper the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - piper_version() is 1.9.3
   - voice en_US-joe-medium installed (piper-voice-en-us-joe)
   - piper_exe installed
   - a missing model is refused
   - piper_create: model, configuration and espeak-ng data loaded
   - defaults from the voice's configuration (length 1, noise 0.5)
   - two sentences: two chunks, the last with PIPER_DONE
   - 22050 Hz
   - phonemes of \"Hello world.\" (en-us, IPA)
   - phonemes of \"This is a test.\"
   - begin and end marks around them
   - phoneme ids: two per phoneme
   - \"Hello world.\": between 0.4 s and 4 s
   - \"This is a test.\": between 0.4 s and 4 s
   - samples finite and within [-1.5, 1.5]
   - real signal in both chunks
   - one sentence at length_scale 2: one chunk
   - clearly longer than at length_scale 1 (more than 1.4 times)
   - echo 'Hello world.' | piper_exe -m <voice> -f out.wav exits 0
   - WAV file written
   - RIFF / WAVE / fmt / data chunks
   - IEEE float, mono, 32 bit
   - 22050 Hz, 88200 bytes per second, 4 bytes per frame
   - length fields: the data's real length (and + 36 in RIFF)
   - the data is whole frames
   - ... and 2 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | piper 1.8.0-r1 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/aarch64le/piper-1.8.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | piper-voice-en-us-joe 1.0.0-r0 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/aarch64le/piper-voice-en-us-joe-1.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.8.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/piper-1.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper-voice-en-us-joe 1.0.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/piper-voice-en-us-joe-1.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.8.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/piper-1.8.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper-voice-en-us-joe 1.0.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/piper-voice-en-us-joe-1.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.8.0-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/piper-1.8.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.9.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/piper-1.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.9.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/piper-1.9.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.9.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/piper-1.9.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | piper 1.8.0-r1 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/x86_64/piper-1.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | piper-voice-en-us-joe 1.0.0-r0 | ✅ PASS | 2026-11-13 | [log](../../tests/logs/x86_64/piper-voice-en-us-joe-1.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.8.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/piper-1.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper-voice-en-us-joe 1.0.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/piper-voice-en-us-joe-1.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.8.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/piper-1.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper-voice-en-us-joe 1.0.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/piper-voice-en-us-joe-1.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.8.0-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/piper-1.8.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.9.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/piper-1.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.9.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/piper-1.9.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | piper 1.9.3-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/piper-1.9.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.9.3**. Kept from earlier: `1.8.0` ([recipe and patches](versions/1.8.0/)), `1.9.0` ([recipe and patches](versions/1.9.0/)), `1.9.2` ([recipe and patches](versions/1.9.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add piper=<version>`), sources in `ported/piper/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates piper`; port one with `scripts/port-update piper`.

<details><summary>recipe.sh</summary>

```bash
# piper: Piper, a fast local neural text to speech system (VITS voices run
# with ONNX Runtime, text turned into phonemes by espeak-ng). This is the
# maintained upstream, OHF-Voice/piper1-gpl (GPL-3.0-or-later): rhasspy/piper
# and rhasspy/piper-phonemize, the earlier C++ program and its phonemizer
# library, are archived, and their successor is no longer split in two --
# libpiper does the phonemizing itself, with espeak-ng's own API. Built from
# its libpiper/ directory: libpiper.so with the C API of piper.h
# (piper_create(), piper_synthesize_start()/_next(): text in, float samples
# out) and piper_exe, the command line program (text on stdin, WAV files or
# raw samples out). The Python package (training, HTTP server) is not built.
#
# A voice is two files, <voice>.onnx and <voice>.onnx.json; none is part of
# this component (ports/piper-voice-en-us-joe is one).
#
# What is different here, and why:
# - espeak-ng is the espeak-ng component, not a private static copy that the
#   build downloads and compiles (patches/0001, PIPER_USE_SYSTEM_ESPEAK_NG):
#   one library and one share/espeak-ng-data on the target. piper_exe then
#   needs no --espeak_data; upstream finds the data through /proc/self/exe,
#   which QNX does not have. libpiper needs
#   espeak_TextToPhonemesWithTerminator(), newer than espeak-ng 1.52.0:
#   ports/espeak-ng backports it.
# - ONNX Runtime is the onnxruntime component through its CMake
#   package, not the 1.22 binary release upstream downloads -- there is none
#   for QNX. (1.9.0 reads the output names with calls 1.20 has, so the
#   replacement patch of earlier versions is gone.)
# - No Japanese voices (patches/0002, PIPER_WITH_JAPANESE=OFF): 1.9.0 fetches
#   OpenJTalk with git during the build and compiles it for the build machine.
#   A Japanese voice is refused at piper_create(), as without its dictionary.
# - patches/0003: QNX's major()/minor() macros against a bundled header.
VERSION=1.9.3; GIT=https://github.com/OHF-Voice/piper1-gpl.git; REF=v1.9.3
SUBDIR=libpiper
DEPS="espeak-ng onnxruntime"
BUILDSYS=cmake
# onnxruntime_DIR: find_package(onnxruntime) must find the staged package;
# if it did not, the build would download a Linux binary.
CMAKE_ARGS_EXTRA=( -DPIPER_USE_SYSTEM_ESPEAK_NG=ON -DPIPER_WITH_JAPANESE=OFF -DPIPER_BUILD_TESTS=OFF
                   -Donnxruntime_DIR="$STAGE$PREFIX/lib/cmake/onnxruntime" )
# -j4: other builds share the machine.
do_build() { cmake --build "$B" -j4; }
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -Dm644 "$SRCROOT/COPYING" "$STAGE$PREFIX/share/licenses/piper/COPYING"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
