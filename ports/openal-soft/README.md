# openal-soft 1.25.2

> Cross-platform 3D audio library implementing the OpenAL API

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/kcat/openal-soft.git (tag `1.25.2`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_openal_soft`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `openal-soft` (programs, shared libraries, run-time data) and `openal-soft-dev` (headers, pkg-config/CMake files, static libraries; needs `openal-soft`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`openal-soft`](https://openqnx.github.io/oss/package/x86_64/openal-soft.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openal-soft.html)) · [`openal-soft-dev`](https://openqnx.github.io/oss/package/x86_64/openal-soft-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openal-soft-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add openal-soft` (dependencies come along); one version: `apk add openal-soft=<version>` | `apk del openal-soft` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install openal-soft` (dependencies first) | `oss-get remove openal-soft` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`openal-soft-dev` the same way, by its own name (`apk add openal-soft-dev`, `oss-get install openal-soft-dev`, by hand with its own file and list `openal-soft-dev.list`); remove it before `openal-soft`, which it needs.

```sh
# on the QNX target, as root
apk add openal-soft openal-soft-dev
apk add qnx-test-openal-soft && /usr/local/bin/qnx-port-tests/test_openal_soft    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del openal-soft openal-soft-dev qnx-test-openal-soft
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/openal-soft.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/openal-soft.list
rm var/lib/manual/openal-soft.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild openal-soft` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.25.2 --recurse-submodules --shallow-submodules \
    https://github.com/kcat/openal-soft.git src/openal-soft
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/openal-soft < ports/openal-soft/patches/0001-qnx-current-path-nothrow.patch
patch -p1 -d src/openal-soft < ports/openal-soft/patches/0002-qnx-libcxx-is-object-vector-types.patch
```

**[`0001-qnx-current-path-nothrow.patch`](patches/0001-qnx-current-path-nothrow.patch)** — QNX: do not abort when the working directory cannot be queried.

> SearchDataFiles() called the throwing std::filesystem::current_path() outside
> any try block. libc++ on QNX sizes the getcwd buffer with
> pathconf(".", _PC_PATH_MAX); when that fails the exception is uncaught and
> the program aborts (openal-info died with SIGABRT while enumerating HRTFs).
> Use the error_code overload; an unknown cwd just means no app-local files.

Touches: `core/helpers.cpp`

**[`0002-qnx-libcxx-is-object-vector-types.patch`](patches/0002-qnx-libcxx-is-object-vector-types.patch)** — Make std::is_object true for GCC vector types on QNX.

> QNX SDP 8.0's libc++, compiled by GCC 12, has no __is_object builtin and
> falls back to "scalar, array, union or class", which a GCC vector type
> (__m128 on x86_64, float32x4_t on aarch64) is not. is_object<__m128> is then
> false, and with it std::movable and libc++'s iterator_traits<T*> (constrained
> on is_object): a pointer to a vector is no contiguous_iterator. Since 1.25
> pffft.cpp, phase_shifter.hpp and the SSE/NEON mixers build std::span and
> std::ranges algorithms over vectors, which then do not compile ("no match for
> operator=", "no match for call to ranges::transform").
>
> A new header specialises std::is_object as true for the complete types the
> fallback misses (not void, function or reference: the standard definition),
> only for libc++ without the builtin on QNX. CMakeLists.txt force-includes it
> into every C++ file, so all translation units agree.

Touches: `CMakeLists.txt`, `common/qnx_is_object.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/openal-soft -B build/$QNX_ARCH/openal-soft -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DALSOFT_EXAMPLES=OFF \
      -DALSOFT_UTILS=ON \
      -DALSOFT_TESTS=OFF \
      -DALSOFT_NO_CONFIG_UTIL=ON \
      -DALSOFT_BACKEND_PIPEWIRE=OFF \
      -DALSOFT_BACKEND_PULSEAUDIO=OFF \
      -DALSOFT_BACKEND_ALSA=OFF \
      -DALSOFT_BACKEND_OSS=OFF \
      -DALSOFT_BACKEND_JACK=OFF \
      -DALSOFT_BACKEND_PORTAUDIO=OFF \
      -DALSOFT_BACKEND_SDL2=OFF \
      -DALSOFT_BACKEND_SNDIO=OFF \
      -DALSOFT_BACKEND_WAVE=ON
cmake --build build/$QNX_ARCH/openal-soft -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/openal-soft
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH openal-soft`.

### 5. What it installs

23 files under `/usr/local`: 3 shared-library entries, 1 programs, 5 headers.

```
/usr/local/lib/libopenal.so
/usr/local/lib/libopenal.so.1
/usr/local/lib/libopenal.so.1.25.2
/usr/local/bin/openal-info
```

The complete list is `stage/<arch>/.manifest/openal-soft` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa openal-soft
ls dists/8.0/*/ | grep '^openal-soft-'
```

This writes `openal-soft-<ver>-r0.tar.gz` (run time) and `openal-soft-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add openal-soft
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/openal-soft-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/openal-soft-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_openal_soft`](../../tests/src/) links openal-soft the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-openal-soft`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-openal-soft
/usr/local/bin/qnx-port-tests/test_openal_soft
```

```
== openal-soft ==
  ok   ...
PASS openal-soft
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_openal_soft` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_openal_soft`](../../tests/src/) -- a program linked against openal-soft the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - scratch directory
   - ALC_SOFT_loopback present
   - loopback entry points
   - alcLoopbackOpenDeviceSOFT
   - 44.1 kHz stereo int16 render format supported
   - loopback context
   - buffer, source, play: no AL error
   - rendered output is not silent
   - 1 kHz tone: ~400 zero crossings in 0.2 s
   - centred source: left == right
   - AL_GAIN 0.5 halves the amplitude
   - alcOpenDevice(NULL) with drivers = wave
   - device is the Wave File Writer
   - configured frequency 22050 applied
   - 0.5 s buffer played to the end
   - wave backend wrote RIFF/WAVE
   - WAV header: 22050 Hz stereo
   - the tone is in the file (>0.25 s of loud stereo samples)
   - openal-info exits 0
   - openal-info: vendor OpenAL Community
   - openal-info lists the Wave File Writer
   - openal-info lists ALC_SOFT_loopback

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | openal-soft 1.24.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/openal-soft-1.24.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | openal-soft 1.24.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/openal-soft-1.24.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.24.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/openal-soft-1.24.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.24.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/openal-soft-1.24.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.25.2-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/aarch64le/openal-soft-1.25.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.25.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/openal-soft-1.25.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | openal-soft 1.24.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/openal-soft-1.24.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | openal-soft 1.24.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/openal-soft-1.24.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.24.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/openal-soft-1.24.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.24.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/openal-soft-1.24.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.25.2-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/x86_64/openal-soft-1.25.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openal-soft 1.25.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/openal-soft-1.25.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.25.2**. Kept from earlier: `1.24.1` ([recipe and patches](versions/1.24.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add openal-soft=<version>`), sources in `ported/openal-soft/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates openal-soft`; port one with `scripts/port-update openal-soft`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.25.2; GIT=https://github.com/kcat/openal-soft.git; REF=1.25.2
CMAKE_ARGS_EXTRA=( -DALSOFT_EXAMPLES=OFF -DALSOFT_UTILS=ON -DALSOFT_TESTS=OFF -DALSOFT_NO_CONFIG_UTIL=ON
                   -DALSOFT_BACKEND_PIPEWIRE=OFF -DALSOFT_BACKEND_PULSEAUDIO=OFF -DALSOFT_BACKEND_ALSA=OFF
                   -DALSOFT_BACKEND_OSS=OFF -DALSOFT_BACKEND_JACK=OFF -DALSOFT_BACKEND_PORTAUDIO=OFF
                   -DALSOFT_BACKEND_SDL2=OFF -DALSOFT_BACKEND_SNDIO=OFF -DALSOFT_BACKEND_WAVE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
